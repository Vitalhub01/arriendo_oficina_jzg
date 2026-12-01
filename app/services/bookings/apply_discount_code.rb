# frozen_string_literal: true

module Bookings
  class ApplyDiscountCode
    def initialize(booking:, code:, actor:)
      @booking = booking
      @raw_code = code
      @actor = actor
    end

    def call
      return failure('No puedes aplicar un código en esta reserva') unless applicable?
      return failure('Ingresa un código') if DiscountCode.normalize_code(@raw_code).blank?

      discount_code = DiscountCode.find_by_normalized(@raw_code)
      return failure('Código no válido') unless discount_code
      return failure('Este código no está vigente') unless discount_code.redeemable_at?
      unless discount_code.applies_to_reservation_mode?(@booking.reschedule_reservation_mode)
        return failure('El código no es válido para el tipo de reserva')
      end
      unless discount_code.applies_to_booking_space?(@booking)
        return failure('El código no aplica a este espacio')
      end
      unless booking_schedule_eligible?(discount_code)
        return failure('El código no aplica al día u horario de esta reserva')
      end
      unless discount_code.within_user_use_limit?(@booking.profesional_id)
        return failure('Ya alcanzaste el máximo de usos de este código')
      end

      promo = compute_promo(discount_code)
      return failure('Este código no aplica a esta reserva') if promo[:promo_cents] <= 0 || promo[:uses] <= 0

      payable_base = payable_amount_before_promo

      ApplicationRecord.transaction do
        release_previous_code!
        discount_code.reserve_redemption!(user_id: @booking.profesional_id, count: promo[:uses])
        apply_to_booking!(discount_code, promo[:promo_cents], promo[:uses], payable_base)
      end

      auto_confirm_if_free!
      Bookings::FinalizeReschedule.new(booking: @booking).call if @booking.confirmed?
      Result.new(success: true, booking: @booking.reload)
    rescue ActiveRecord::RecordInvalid
      failure('Este código ya no tiene usos disponibles')
    end

    private

    def applicable?
      return false unless @actor.admin? || @booking.profesional_id == @actor.id

      @booking.pending_payment? && !@booking.payment_expired?
    end

    def booking_schedule_eligible?(discount_code)
      return discount_code.applies_to_booking_schedule?(@booking) unless hourly_promo_mode?

      hourly_slot_intervals.any? do |slot_start, slot_end|
        discount_code.applies_to_hour_slot?(@booking, slot_start, slot_end)
      end
    end

    def hourly_promo_mode?
      @booking.reschedule_reservation_mode == 'hora'
    end

    def compute_promo(discount_code)
      return compute_single_promo(discount_code) unless hourly_promo_mode?

      compute_hourly_promo(discount_code)
    end

    def compute_single_promo(discount_code)
      payable_base = payable_amount_before_promo
      promo_cents = discount_code.discount_cents_for(payable_base)
      { promo_cents: promo_cents, uses: promo_cents.positive? ? 1 : 0 }
    end

    def compute_hourly_promo(discount_code)
      intervals = hourly_slot_intervals
      eligible_indices = intervals.each_index.select do |index|
        slot_start, slot_end = intervals[index]
        discount_code.applies_to_hour_slot?(@booking, slot_start, slot_end)
      end
      return { promo_cents: 0, uses: 0 } if eligible_indices.empty?

      uses_cap = [
        eligible_indices.size,
        discount_code.remaining_uses_for_user(@booking.profesional_id),
        discount_code.remaining_global_uses
      ].compact.min
      return { promo_cents: 0, uses: 0 } if uses_cap <= 0

      selected_indices = eligible_indices.first(uses_cap)
      slot_amounts = slot_payable_base_cents(intervals, selected_indices)
      promo_cents = slot_amounts.sum { |cents| discount_code.discount_cents_for(cents) }

      { promo_cents: promo_cents, uses: selected_indices.size }
    end

    def slot_payable_base_cents(intervals, indices)
      slot_nominals = intervals.map { |slot_start, _| @booking.space.price_per_slot_at(slot_start) }
      nominal_total = indices.sum { |index| slot_nominals[index] }
      reservation_base = @booking.pricing_base_amount_cents

      indices.map do |index|
        if nominal_total.positive? && reservation_base.positive?
          (reservation_base * slot_nominals[index] / nominal_total.to_f).round
        else
          slot_nominals[index]
        end
      end
    end

    def hourly_slot_intervals
      slot_minutes = @booking.space.slot_duration_minutes
      @booking.slot_count.times.map do |index|
        slot_start = @booking.start_at + (index * slot_minutes).minutes
        [slot_start, slot_start + slot_minutes.minutes]
      end
    end

    def payable_amount_before_promo
      @booking.total_amount_cents.to_i + @booking.promo_discount_cents.to_i
    end

    def release_previous_code!
      previous = @booking.discount_code
      return unless previous

      uses = previous_redemption_uses
      previous.release_redemption!(count: uses)
    end

    def previous_redemption_uses
      uses = @booking.promo_discount_uses.to_i
      uses = 1 if uses <= 0

      uses
    end

    def apply_to_booking!(discount_code, promo_cents, uses, payable_base)
      new_total = [payable_base - promo_cents, 0].max
      @booking.update!(
        discount_code: discount_code,
        promo_discount_cents: promo_cents,
        promo_discount_uses: uses,
        total_amount_cents: new_total
      )
      invalidate_stale_payment_preference!
    end

    def invalidate_stale_payment_preference!
      payment = @booking.payment
      return unless payment&.pending?
      return if payment.amount_cents == @booking.total_amount_cents

      payment.update!(
        mercadopago_preference_id: nil,
        amount_cents: @booking.total_amount_cents
      )
    end

    def auto_confirm_if_free!
      return unless @booking.total_amount_cents.zero?

      @booking.update!(status: :confirmed, payment_expires_at: nil)
    end

    def failure(message)
      Result.new(success: false, errors: [message])
    end

    class Result
      attr_reader :booking, :errors

      def initialize(success:, booking: nil, errors: [])
        @success = success
        @booking = booking
        @errors = errors
      end

      def success?
        @success
      end
    end
  end
end
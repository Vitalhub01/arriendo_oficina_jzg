# frozen_string_literal: true

class DiscountCode < ApplicationRecord
  include DiscountCodeRestrictions

  has_many :bookings, dependent: :nullify

  enum :discount_type, { percent: 0, fixed_amount: 1 }

  validates :code, presence: true, uniqueness: { case_sensitive: false }
  validates :starts_at, :ends_at, presence: true
  validates :percent, numericality: { only_integer: true, in: 1..100 }, if: :percent?
  validates :amount_cents, numericality: { only_integer: true, greater_than: 0 }, if: :fixed_amount?
  validate :ends_after_starts
  validate :discount_value_present
  validate :at_least_one_booking_type

  before_validation :normalize_code

  scope :active, -> { where(active: true) }

  def self.find_by_normalized(code)
    normalized = normalize_code(code)
    return if normalized.blank?

    find_by('lower(code) = ?', normalized.downcase)
  end

  def self.normalize_code(raw)
    raw.to_s.strip.upcase.gsub(/\s+/, '')
  end

  def redeemable_at?(time = Time.current)
    active? && time >= starts_at && time <= ends_at && within_use_limit?
  end

  def within_use_limit?
    remaining_global_uses.nil? || remaining_global_uses.positive?
  end

  def remaining_global_uses
    return if max_uses.blank?

    max_uses - redemptions_count
  end

  def remaining_uses_for_user(user_id)
    return if max_uses_per_user.blank?

    max_uses_per_user - redemptions_count_for_user(user_id)
  end

  def discount_cents_for(payable_cents)
    payable = payable_cents.to_i
    return 0 if payable <= 0

    if percent?
      (payable * percent / 100.0).round
    else
      [amount_cents.to_i, payable].min
    end
  end

  def reserve_redemption!(user_id:, count: 1)
    count = count.to_i
    raise ActiveRecord::RecordInvalid, self if count <= 0

    with_lock do
      raise ActiveRecord::RecordInvalid, self unless redeemable_at?
      raise ActiveRecord::RecordInvalid, self unless redeemable_for_count?(count)
      raise ActiveRecord::RecordInvalid, self unless within_user_use_limit?(user_id, additional_uses: count)

      increment!(:redemptions_count, count)
    end
  end

  def release_redemption!(count: 1)
    count = count.to_i
    return if count <= 0

    with_lock do
      release_count = [count, redemptions_count].min
      return if release_count <= 0

      decrement!(:redemptions_count, release_count)
    end
  end

  def redeemable_for_count?(count)
    return false unless active?
    return false unless Time.current >= starts_at && Time.current <= ends_at
    return true if max_uses.blank?

    redemptions_count + count.to_i <= max_uses
  end

  def display_discount
    if percent?
      "#{percent}%"
    else
      Money.new(amount_cents, 'CLP').format(no_cents_if_whole: true)
    end
  end

  def applies_to_booking?(booking)
    applies_to_reservation_mode?(booking.reschedule_reservation_mode) &&
      applies_to_booking_space?(booking) &&
      applies_to_booking_schedule?(booking)
  end

  # Admin labels "Por hora", "Por bloque" and "Jornada" match reservation_mode (hora/bloque/jornada),
  # not the booking_type enum (hourly/slot_based are named after pricing, not the UI).
  def applies_to_reservation_mode?(mode)
    case mode.to_s
    when 'hora'
      applies_to_hourly?
    when 'bloque'
      applies_to_slot_based?
    when 'jornada'
      applies_to_jornada?
    else
      false
    end
  end

  def display_booking_types
    labels = []
    labels << 'Hora' if applies_to_hourly?
    labels << 'Bloque' if applies_to_slot_based?
    labels << 'Jornada' if applies_to_jornada?
    labels.join(', ')
  end

  private

  def normalize_code
    self.code = self.class.normalize_code(code)
  end

  def ends_after_starts
    return unless starts_at && ends_at

    errors.add(:ends_at, 'debe ser posterior al inicio') if ends_at <= starts_at
  end

  def discount_value_present
    if percent? && percent.blank?
      errors.add(:percent, :blank)
    elsif fixed_amount? && amount_cents.blank?
      errors.add(:amount_cents, :blank)
    end
  end

  def at_least_one_booking_type
    return if applies_to_hourly? || applies_to_slot_based? || applies_to_jornada?

    errors.add(:base, 'Selecciona al menos un tipo de reserva')
  end
end

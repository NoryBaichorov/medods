# frozen_string_literal: true

# Task это серия задач (повторяемость)
# Одиночная задача это частный случай с recurrence_type "none"
# Конкретные выпадения не хранятся заранее, для этого есть Recurrence::Expander и TaskOccurrences::WindowQuery
class Task < ApplicationRecord
  has_and_belongs_to_many :tags
  has_many :task_occurrences, dependent: :destroy

  RECURRENCE_TYPES = Recurrence::Expander::TYPES

  validates :name, presence: true
  validates :default_status, inclusion: { in: TaskOccurrence::STATUSES }
  validates :recurrence_type, inclusion: { in: RECURRENCE_TYPES }
  validates :recurrence_interval, numericality: { only_integer: true, greater_than: 0 }
  validates :starts_on, presence: true
  validate :ends_on_after_starts_on
  validate :recurrence_config_valid

  scope :active_between, lambda { |from, to|
    where("starts_on <= ?", to).where("ends_on IS NULL OR ends_on >= ?", from)
  }

  def occurrences_between(from, to)
    TaskOccurrences::WindowQuery.new(scope: Task.where(id: id), from: from, to: to).call
  end

  # возвращаем нил, если дата не входит в расписание повторений
  def occurrence_on(date)
    return nil unless Recurrence::Expander.new(self).dates_between(date, date).include?(date)

    task_occurrences.find_by(occurrence_date: date) ||
      task_occurrences.new(occurrence_date: date, status: default_status)
  end

  # если дата не указана, то ставим текущую
  def scheduled_at_for(date)
    return date.in_time_zone if scheduled_time.blank?

    Time.zone.local(date.year, date.month, date.day,
                    scheduled_time.hour, scheduled_time.min, scheduled_time.sec)
  end

  private

  def ends_on_after_starts_on
    return if ends_on.blank? || starts_on.blank?

    errors.add(:ends_on, "Дата зваершения задачи должна быть в день старта, либо после!") if ends_on < starts_on
  end

  # проверка на наличие/валидность дат
  def recurrence_config_valid
    case recurrence_type
    when "monthly"
      days = Array(recurrence_config["days"]).map(&:to_i)
      if days.empty? || days.any? { |d| d < 1 || d > 31 }
        errors.add(:recurrence_config, "Для ежемесячных задач требуется выбрать дни с 1 по 31 числа")
      end
    when "specific_dates"
      dates = Array(recurrence_config["dates"])
      if dates.empty?
        errors.add(:recurrence_config, "Список задач не должен быть пуст!")
      elsif dates.any? { |d| !valid_date_string?(d) }
        errors.add(:recurrence_config, "Дата должны быть формата (ГГГГ-ММ-ДД)")
      end
    end
  end

  # проверка на валидацию даты
  def valid_date_string?(value)
    return true if value.is_a?(Date)

    Date.iso8601(value.to_s)
    true
  rescue ArgumentError, Date::Error, TypeError
    false
  end
end

# frozen_string_literal: true

# Если задача повторяющаяся и идет по расписанию, то ничего нового не записываем
class TaskOccurrence < ApplicationRecord
  include AASM

  STATUSES = %w[new in_progress done cancelled].freeze

  belongs_to :task

  validates :occurrence_date, presence: true
  validates :occurrence_date, uniqueness: { scope: :task_id }
  validates :status, inclusion: { in: STATUSES }

  aasm column: :status do
    state :new, initial: true
    state :in_progress, :done, :cancelled

    event :start do
      transitions from: %i[new], to: :in_progress
    end

    event :complete do
      transitions from: %i[new in_progress], to: :done
    end

    event :cancel do
      transitions from: %i[new in_progress done], to: :cancelled
    end

    event :reopen do
      transitions from: %i[done cancelled], to: :new
    end
  end

  def virtual?
    new_record?
  end

  def effective_name
    name.presence || task.name
  end

  def effective_description
    description.presence || task.description
  end

  def effective_scheduled_at
    scheduled_at || task.scheduled_at_for(occurrence_date)
  end

  # Идентификатор экземпляра для API: "<task_id>:<date>"
  def composite_id
    "#{task_id}:#{occurrence_date.iso8601}"
  end
end

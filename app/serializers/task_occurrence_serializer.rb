# frozen_string_literal: true

class TaskOccurrenceSerializer < ActiveModel::Serializer
  attributes :id, :task_id, :occurrence_date, :status,
             :scheduled_at, :name, :description, :persisted

  def id
    object.composite_id
  end

  def scheduled_at
    object.effective_scheduled_at
  end

  def name
    object.effective_name
  end

  def description
    object.effective_description
  end

  def persisted
    object.persisted?
  end
end

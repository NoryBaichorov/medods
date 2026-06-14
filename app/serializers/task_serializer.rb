# frozen_string_literal: true

class TaskSerializer < ActiveModel::Serializer
  attributes :id, :name, :description, :default_status,
             :recurrence_type, :recurrence_interval, :recurrence_config,
             :starts_on, :ends_on, :scheduled_time

  has_many :tags

  def scheduled_time
    object.scheduled_time&.strftime("%H:%M")
  end
end

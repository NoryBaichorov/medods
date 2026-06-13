# frozen_string_literal: true

class Task < ApplicationRecord
  has_and_belongs_to_many :tags

  include AASM

  aasm do
    state :sleeping, initial: true
    state :processing, :finishing

    event :start do
      transitions from: :sleeping, to: :processing
    end

    event :finish do
      transitions from: :processing, to: :finishing
    end
  end
end

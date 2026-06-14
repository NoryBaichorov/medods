# frozen_string_literal: true

class Tag < ApplicationRecord
  has_and_belongs_to_many :tasks

  REQUIRED_NAMES = [ "отчетность", "операции", "звонок" ].freeze

  validates :name, presence: true, uniqueness: true

  before_update :prevent_required_change
  before_destroy :prevent_required_change

  scope :required, -> { where(required: true) }

  private

  # провверка на удаление/редактирование системных тегов
  def prevent_required_change
    return unless required?

    errors.add(:base, "Системный тег нельзя изменить или удалить")
    throw :abort
  end
end

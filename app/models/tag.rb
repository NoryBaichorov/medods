# frozen_string_literal: true

class Tag < ApplicationRecord
  has_and_belongs_to_many :tasks

  validates :name, presence: true, uniqueness: true # чтобы не плодить кучу одинаковых тегов в таблице

  before_destroy :check_is_required?
  before_update :check_is_required?

  private

  # проверка на удаление/редактирование обязательных тегов
  def check_is_required?
    throw :abort if required
  end
end

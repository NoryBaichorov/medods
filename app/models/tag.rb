# frozen_string_literal: true

class Tag < ApplicationRecord
  has_and_belongs_to_many :tasks

  validates :name, presence: true, uniqueness: true # чтобы не плодить кучу одинаковых тегов в таблице

  before_destroy :check_is_required

  private

  def check_is_required
    false if required?
  end
end

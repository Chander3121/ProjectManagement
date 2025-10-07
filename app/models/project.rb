class Project < ApplicationRecord
	belongs_to :manager, class_name: 'User', foreign_key: 'manager_id'
  has_many :tasks

  validates :name, presence: true
  validates :manager_id, presence: true
end

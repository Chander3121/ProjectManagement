class Task < ApplicationRecord
  belongs_to :project
  belongs_to :assignee, class_name: 'User', foreign_key: 'assignee_id'

  validates :title, presence: true
  validates :assignee_id, presence: true
  validates :project_id, presence: true
  validates_uniqueness_of :title, scope: :project_id
end

class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  enum :role, { admin: 0, manager: 1, employee: 2 }

  has_many :projects, foreign_key: :manager_id
  has_many :tasks, foreign_key: :assignee_id

  validates :name, presence: true

  def admin?
    role == 'admin'
  end
end

# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end


# Clear existing data to avoid duplicates
User.destroy_all
Project.destroy_all
Task.destroy_all

# Create Admin, Manager, and Employee Users
admin = User.create!(
  name: "Admin User",
  email: "admin@example.com",
  password: "password123",
  role: :admin
)

manager1 = User.create!(
  name: "Manager UserOne",
  email: "manager1@example.com",
  password: "password123",
  role: :manager
)

manager2 = User.create!(
  name: "Manager UserTwo",
  email: "manager2@example.com",
  password: "password123",
  role: :manager
)

employee1 = User.create!(
  name: "Employee One",
  email: "employee1@example.com",
  password: "password123",
  role: :employee
)

employee2 = User.create!(
  name: "Employee Two",
  email: "employee2@example.com",
  password: "password123",
  role: :employee
)

# Create Projects
project1 = Project.create!(
  name: "Project Alpha",
  manager_id: manager1.id,
  description: "This is the first project",
  status: "Active"
)

project2 = Project.create!(
  name: "Project Beta",
  manager_id: manager1.id,
  description: "This is the second project",
  status: "Inactive"
)

# Create Tasks for Project Alpha
task1 = Task.create!(
  title: "Task 1 for Project Alpha",
  project_id: project1.id,
  assignee_id: employee1.id,
  status: "In Progress",
  due_date: "2025-10-15",
  priority: "High"
)

task2 = Task.create!(
  title: "Task 2 for Project Alpha",
  project_id: project1.id,
  assignee_id: employee2.id,
  status: "Pending",
  due_date: "2025-10-20",
  priority: "Medium"
)

# Create Tasks for Project Beta
task3 = Task.create!(
  title: "Task 1 for Project Beta",
  project_id: project2.id,
  assignee_id: employee1.id,
  status: "Completed",
  due_date: "2025-09-15",
  priority: "Low"
)

task4 = Task.create!(
  title: "Task 2 for Project Beta",
  project_id: project2.id,
  assignee_id: employee2.id,
  status: "Pending",
  due_date: "2025-10-30",
  priority: "High"
)

puts "Seeding complete!"

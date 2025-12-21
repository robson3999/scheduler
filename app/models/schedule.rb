class Schedule < ApplicationRecord
  has_many :shifts
  has_many :users, through: :shifts
  enum :schedule_type, { daily: 0, weekly: 1 }
end

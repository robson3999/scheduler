class User < ApplicationRecord
  has_many :shifts
  has_many :schedules, through: :shifts
end

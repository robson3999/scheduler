# frozen_string_literal: true

require_relative "user"

# A class responsible for managing on-call schedules for users.
# Takes a list of users and prepares their on-call schedules.
# An on-call schedule is a list of days assigned to each user.
# Example usage:
#  users = [User.new(name: 'Alice'), User.new(name: 'Bob')]
#  scheduler = Scheduler.new(users: users)
#  scheduler.prepare_on_call_schedule
#  scheduler.schedules
#  # => { 'Alice' => ['2024-07-01', '2024-07-03'],
#         'Bob' => ['2024-07-02', '2024-07-04'] }
class Scheduler
  attr_reader :users, :rotation, :start_date, :end_date
  attr_accessor :schedules

  # Initializes the Scheduler with a list of users and a rotation strategy.
  # @param users [Array<User>] List of users to be scheduled.
  # @param rotation [Symbol] Rotation strategy (:daily or :weekly).
  # @param start_date [Date] The date to start the schedule from.
  def initialize(users: [], rotation: :daily, start_date: Date.today)
    @users = users
    @rotation = rotation
    @start_date = start_date
    @end_date = compute_end_date
    @schedules = {}
  end

  # Prepares the on-call schedule based on the rotation strategy.
  # Splits the days between start_date and end_date among users evenly.
  # @return [Hash{String => Array<String>}] A hash mapping user names to their assigned on-call days.
  def prepare_on_call_schedule
    return "No users" if users.empty?

    case rotation
    when :daily
      prepare_daily_schedule
    when :weekly
      prepare_weekly_schedule
    else
      raise ArgumentError, "Unsupported rotation: #{rotation}"
    end
  end

  # Prints the schedule for a specific user.
  # Groups days by month for better readability.
  # Example output:
  # Schedule for Alice:
  # January:
  #   2024-01-01
  #   2024-01-15
  # February:
  #   2024-02-10
  # @param user [User] The user whose schedule is to be printed.
  def print_schedule_for_user(user:)
    assigned_days = schedules[user.name] || []
    puts "On-call schedule for #{user.name}:"
    grouped_by_month = assigned_days.group_by { |day| day.strftime("%B %Y") }
    grouped_by_month.each do |month, days|
      puts "#{month}:"
      days.each do |day|
        puts "  #{day}"
      end
    end
  end

  private

  def prepare_daily_schedule
    days = (start_date..end_date).to_a
    user_count = users.length
    days.each_with_index do |day, index|
      user_index = index % user_count
      user_name = users[user_index].name
      schedules[user_name] ||= []
      schedules[user_name] << day
    end
    puts "Daily schedule prepared."
    puts "Schedules:"
    users.each do |user|
      puts "#{user.name}: #{schedules[user.name].count} days"
    end
    puts "Total days scheduled: #{days.count}"
  end

  def prepare_weekly_schedule
    days = (start_date..end_date).to_a
    user_count = users.length
    week_count = (days.size / 7.0).ceil
    week_count.times do |week_index|
      user_index = week_index % user_count
      user_name = users[user_index].name
      schedules[user_name] ||= []
      week_days = days.slice(week_index * 7, 7) || []
      week_days.each do |day|
        schedules[user_name] << day
      end
    end
    puts "Weekly schedule prepared."
    puts "Schedules:"
    users.each do |user|
      puts "#{user.name}: #{schedules[user.name].count} days"
    end
    puts "Total days scheduled: #{days.count}"
  end

  def compute_end_date
    year = start_date.year
    Date.new(year, 12, 31)
  end
end

robert = User.new(name: "Robert")
marek = User.new(name: "Marek")
users = [ robert, User.new(name: "Damian"), User.new(name: "Kamil"), User.new(name: "Henryk"), User.new(name: "Radek"), User.new(name: "Szymon"), marek ]
puts "Initializing scheduler with daily rotation"
daily_scheduler = Scheduler.new(users: users, rotation: :daily, start_date: Date.new(2025,
1, 7))
daily_scheduler.prepare_on_call_schedule

puts "Initializing scheduler with weekly rotation"
weekly_scheduler = Scheduler.new(users: users, rotation: :weekly, start_date: Date.new(2025, 1, 7))
weekly_scheduler.prepare_on_call_schedule
weekly_scheduler.print_schedule_for_user(user: robert)
weekly_scheduler.print_schedule_for_user(user: marek)

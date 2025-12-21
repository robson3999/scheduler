# frozen_string_literal: true

class ShiftsScheduler
  def initialize(schedule:, users:)
    @schedule = schedule
    @users = users
    @start_date = schedule.start_date
    @end_date = schedule.end_date
    @rotation = schedule.schedule_type.to_sym
  end

  attr_reader :schedule, :users, :start_date, :end_date, :rotation

  # Prepares the on-call schedule based on the rotation strategy.
  # Splits the days between start_date and end_date among users evenly.
  # @return [Hash{String => Array<String>}] A hash mapping user names to their assigned on-call days.
  def prepare_on_call_schedule
    return if users.empty?
    return unless schedule.shifts.empty?

    case rotation
    when :daily
      prepare_daily_schedule
    when :weekly
      prepare_weekly_schedule
    else
      raise ArgumentError, "Unsupported rotation: #{rotation}"
    end
  end

  private

  def prepare_daily_schedule
    days = (start_date..end_date).to_a
    user_count = users.length
    days.each_with_index do |day, index|
      user_index = index % user_count
      user = users[user_index]
      create_shift!(user_id: user.id, day: day)
    end
  end

  def prepare_weekly_schedule
    days = (start_date..end_date).to_a
    user_count = users.length
    week_count = (days.size / 7.0).ceil
    week_count.times do |week_index|
      user_index = week_index % user_count
      user = users[user_index]
      week_days = days.slice(week_index * 7, 7) || []
      week_days.each do |day|
        create_shift!(user_id: user.id, day: day)
      end
    end
  end

  def create_shift!(user_id:, day:)
    Shift.create!(
      user_id: user_id,
      schedule_id: schedule.id,
      start_time: day.beginning_of_day,
      end_time: day.end_of_day
    )
  end
end

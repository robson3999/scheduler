json.extract! schedule, :id, :name, :schedule_type, :start_date, :end_date, :description, :created_at, :updated_at
json.url schedule_url(schedule, format: :json)

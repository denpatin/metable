if defined?(Prosopite)
  Prosopite.raise = Rails.env.test?
  Prosopite.rails_logger = Rails.env.development?
  Prosopite.allow_stack_paths = [
    /Activity\.warm_labels/,
    /Backup#dump/,
    /Materializer::/,
    /MetaTable#destroy_dependents/,
    /RecordsHelper#reference_options/,
    /Store::Base#warm_rows/,
    /Store::Sql#counts/,
    /Uploads::Sweeper/,
    /WidgetQuery#(activities|cached|records)/
  ]
end

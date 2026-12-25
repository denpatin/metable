class SwitchJob < ApplicationJob
  def perform(switch_id, user_id, force)
    Current.session = Session.new(user: User.find_by(id: user_id))
    Switch.find(switch_id).run(force: force)
  end
end

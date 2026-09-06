module DataMode
  METABLE = "metable"
  MATERIALIZED = "materialized"

  def self.current = Setting.get("data_mode") || METABLE

  def self.materialized? = current == MATERIALIZED

  def self.set(mode)
    Setting.set("data_mode", mode)
    Store.reset!
  end
end

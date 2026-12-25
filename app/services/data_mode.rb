module DataMode
  extend self

  class Conflict < StandardError
  end

  METABLE = "metable".freeze
  MATERIALIZED = "materialized".freeze

  def current = DataState.current.mode

  def materialized? = current == MATERIALIZED

  def hold
    ActiveRecord::Base.transaction do
      state = DataState.lock.find(DataState.current.id)
      forget if state.version != DataState.current.version || state.mode != current
      Current.data_state = state
      yield state.mode
    end
  end

  def switch(from:, to:)
    hold do |mode|
      raise Conflict, "already #{to}" if mode != from

      yield.tap do
        DataState.current.update!(mode: to)
        SchemaSync.bump!
      end
    end

  ensure
    forget
  end

  private

  def forget
    Current.data_state = nil
    Store.reset!
  end
end

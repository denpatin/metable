require "test_helper"

require_relative "store_behavior"

class StoreEavTest < ActiveSupport::TestCase
  include StoreBehavior

  setup do
    @authors, @books = build_library
  end

  def store = (@store ||= Store::Eav.new)
end

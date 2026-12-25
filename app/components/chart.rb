module Chart
  PALETTE = %w[#2563eb #0ea5e9 #10b981 #f59e0b #ef4444 #8b5cf6 #14b8a6 #f97316 #64748b #ec4899 #84cc16 #06b6d4].freeze
  WIDTH = 400

  def self.for(type) = {"line" => Line, "pie" => Pie}.fetch(type, Bar)

  def self.color(index) = PALETTE[index % PALETTE.size]
end

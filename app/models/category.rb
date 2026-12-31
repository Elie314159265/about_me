# A subject category from config/categories.yml,
# such as eess.SY (Systems and Control) in Electrical Engineering and Systems Science.
Category = Data.define(:code, :name, :group) do
  def self.groups
    @groups ||= YAML.load_file(Rails.root.join("config/categories.yml")).to_h do |group, categories|
      [ group, categories.map { |code, name| new(code:, name:, group:) } ]
    end
  end

  def self.all = groups.values.flatten

  def self.find(code)
    all.find { |category| category.code == code } or
      raise ActiveRecord::RecordNotFound, "Unknown category: #{code.inspect} (see config/categories.yml)"
  end

  def to_param = code

  # Published Markdown articles and LaTeX papers in this category, newest first.
  def entries
    (Article.all + Paper.all).select { |entry| entry.category == self }.sort_by { |entry| [ entry.date, entry.slug ] }.reverse
  end
end

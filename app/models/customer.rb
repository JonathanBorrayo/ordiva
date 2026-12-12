class Customer < ApplicationRecord
  has_many :sales, dependent: :restrict_with_error
  enum :segment, { regular: 0, frecuente: 1, mayorista: 2 }

  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :name, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true

  def initials
    name.split.first(2).map { |word| word[0] }.join.upcase
  end
end
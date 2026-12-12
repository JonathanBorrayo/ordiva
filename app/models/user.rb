class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  enum :role, { empleado: 0, administrador: 1 }
  has_many :stock_movements, dependent: :nullify
  has_many :sales, dependent: :restrict_with_error
  validates :name, presence: true

  before_create { self.role = :administrador if User.none? }
end
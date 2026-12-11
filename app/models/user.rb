class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  enum :role, { empleado: 0, administrador: 1 }
  has_many :stock_movements, dependent: :nullify
  validates :name, presence: true

  before_create { self.role = :administrador if User.none? }
end
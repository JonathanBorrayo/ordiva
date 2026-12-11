require "test_helper"

class CustomerTest < ActiveSupport::TestCase
  test "el nombre es obligatorio" do
    assert_not Customer.new(name: "").valid?
  end

  test "guarda el correo en minúsculas y sin espacios" do
    customer = Customer.create!(name: "Diego", email: "  Diego.H@Ejemplo.COM ")
    assert_equal "diego.h@ejemplo.com", customer.email
  end

  test "rechaza un correo mal escrito" do
    assert_not Customer.new(name: "Diego", email: "diego@").valid?
  end

  test "iniciales" do
    assert_equal "CL", customers(:esquina).initials
  end
end
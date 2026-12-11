require "test_helper"

class StockMovementTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  setup { @cafe = products(:cafe) }

  test "una entrada suma al stock" do
    @cafe.stock_movements.create!(kind: :entrada, quantity: 10)
    assert_equal 60, @cafe.reload.stock
  end

  test "una salida resta del stock" do
    @cafe.stock_movements.create!(kind: :salida, quantity: 5)
    assert_equal 45, @cafe.reload.stock
  end

  test "una salida no puede superar las existencias" do
    movement = @cafe.stock_movements.build(kind: :salida, quantity: 51)
    assert_not movement.save
    assert_includes movement.errors[:quantity], "supera las existencias"
    assert_equal 50, @cafe.reload.stock
  end

  test "un ajuste negativo no puede dejar el stock en negativo" do
    movement = @cafe.stock_movements.build(kind: :ajuste, quantity: -60)
    assert_not movement.save
    assert_equal 50, @cafe.reload.stock
  end

  test "un ajuste puede restar" do
    @cafe.stock_movements.create!(kind: :ajuste, quantity: -3)
    assert_equal 47, @cafe.reload.stock
  end

  test "la cantidad no puede ser cero" do
    assert_not @cafe.stock_movements.build(kind: :entrada, quantity: 0).valid?
  end

  test "avisa por correo al cruzar el mínimo" do
    assert_enqueued_with(job: LowStockAlertJob, args: [ @cafe.id ]) do
      @cafe.stock_movements.create!(kind: :salida, quantity: 40) # 50 -> 10, mínimo 10
    end
  end

  test "no avisa si el producto ya estaba abajo del mínimo" do
    taza = products(:taza)
    taza.stock_movements.create!(kind: :salida, quantity: 2) # 12 -> 10, cruza
    assert_no_enqueued_jobs(only: LowStockAlertJob) do
      taza.stock_movements.create!(kind: :salida, quantity: 1) # 10 -> 9, ya estaba abajo
    end
  end
end
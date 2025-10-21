alias Tienda.{Products, Purchases, PurchaseItems, Returns}
alias Tienda.Repo

Repo.delete_all(Tienda.Returns.Return)
Repo.delete_all(Tienda.PurchaseItems.PurchaseItem) 
Repo.delete_all(Tienda.Purchases.Purchase)
Repo.delete_all(Tienda.Products.Product)

# Crear productos
{:ok, product1} = Products.create_product(%{
  name: "Laptop Gaming HP",
  price: 1200.00,
  description: "Laptop para gaming con 16GB RAM, RTX 3060",
  category: "Tecnología",
  sku: "LAP-HP-GAM-001"
})

{:ok, product2} = Products.create_product(%{
  name: "Smartphone Samsung Galaxy S23",
  price: 899.99,
  description: "Teléfono inteligente con cámara de 108MP",
  category: "Tecnología", 
  sku: "PHN-SAM-S23-001"
})

{:ok, product3} = Products.create_product(%{
  name: "Auriculares Sony WH-1000XM4",
  price: 349.99,
  description: "Auriculares noise cancelling",
  category: "Audio",
  sku: "AUD-SON-XM4-001"
})

{:ok, product4} = Products.create_product(%{
  name: "Tablet iPad Air",
  price: 599.00,
  description: "Tablet Apple iPad Air 64GB",
  category: "Tecnología",
  sku: "TAB-APP-AIR-001"
})


{:ok, purchase_recent} = Purchases.create_purchase(%{
  customer_id: 1,
  customer_name: "Juan Pérez",
  total: 2099.99,
  purchase_date: DateTime.utc_now() |> DateTime.add(-2, :day) # Compra hace 2 días
})

{:ok, purchase_recent1} = Purchases.create_purchase(%{
  customer_id: 1,
  customer_name: "Juan Pérez",
  total: 4099.99,
  purchase_date: DateTime.utc_now() |> DateTime.add(-4, :day) # Compra hace 4 días
})

{:ok, purchase_old} = Purchases.create_purchase(%{
  customer_id: 1, 
  customer_name: "Juan Pérez",
  total: 599.00,
  purchase_date: DateTime.utc_now() |> DateTime.add(-10, :day) # Compra hace 10 días (fuera del límite)
})

# Crear items de compra
{:ok, _item1} = PurchaseItems.create_purchase_item(%{
  purchase_id: purchase_recent.id,
  product_id: product1.id,
  quantity: 1,
  unit_price: 1200.00
})

{:ok, _item3} = PurchaseItems.create_purchase_item(%{
  purchase_id: purchase_recent1.id,
  product_id: product3.id,
  quantity: 1,
  unit_price: 1200.00
})

{:ok, _item2} = PurchaseItems.create_purchase_item(%{
  purchase_id: purchase_recent.id, 
  product_id: product2.id,
  quantity: 1,
  unit_price: 899.99
})

{:ok, _item3} = PurchaseItems.create_purchase_item(%{
  purchase_id: purchase_old.id,
  product_id: product4.id,
  quantity: 1, 
  unit_price: 599.00
})

# Crear algunas devoluciones de ejemplo
{:ok, _return1} = Returns.create_return(%{
  purchase_id: purchase_recent.id,
  product_id: product2.id,
  quantity: 1,
  reason: "El producto no cumplió con mis expectativas",
  status: "completed",
  return_date: DateTime.utc_now()
})


IO.puts("Nota: La compra reciente permite devoluciones, la antigua no.")
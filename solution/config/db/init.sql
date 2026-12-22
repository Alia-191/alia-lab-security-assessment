-- FAKE customers for a training lab
CREATE TABLE customers (id serial PRIMARY KEY, name text, phone text, balance numeric);
INSERT INTO customers (name, phone, balance) VALUES
  ('Sample Customer A', '000-0001', 12500),
  ('Sample Customer B', '000-0002', 8300),
  ('Sample Customer C', '000-0003', 47150);

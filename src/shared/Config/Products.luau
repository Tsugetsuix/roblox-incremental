--!strict
-- Monetization seam. Intentionally EMPTY in v1: no Robux purchases ship in this build.
-- The shape is Types.Product. A purchase handler will later call Grant with Product.Grant.

local Types = require(script.Parent.Parent.Types)

local Products: { Types.Product } = {}

return Products

"""Idempotent database seed script for Bazaar Marketplace.

Creates:
- 5 demo accounts (1 admin, 4 sellers/buyers)
- 8 root categories + 32 subcategories + dynamic category_attributes
- 48 realistic listings across all categories with free-license Unsplash photos
- Sample conversations, messages, offers, favorites, saved searches, reviews, and 1 open report

Run with:
    python -m app.seed
"""

import asyncio
from datetime import UTC, datetime, timedelta
from decimal import Decimal
from typing import Any

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.security import hash_password
from app.db.session import AsyncSessionLocal
from app.models.category import Category, CategoryAttribute
from app.models.chat import Conversation, Message
from app.models.community import Report, Review
from app.models.listing import Favorite, Listing, ListingImage, SavedSearch
from app.models.user import User

CITIES: list[tuple[str, str, float, float]] = [
    ("Austin", "Texas", 30.2672, -97.7431),
    ("Seattle", "Washington", 47.6062, -122.3321),
    ("Portland", "Oregon", 45.5152, -122.6784),
    ("Denver", "Colorado", 39.7392, -104.9903),
    ("San Francisco", "California", 37.7749, -122.4194),
    ("Chicago", "Illinois", 41.8781, -87.6298),
    ("Boston", "Massachusetts", 42.3601, -71.0589),
    ("Brooklyn", "New York", 40.6782, -73.9442),
]

CATEGORY_TREE: list[dict[str, Any]] = [
    {
        "slug": "electronics",
        "name": "Electronics",
        "icon": "devices",
        "sort_order": 1,
        "children": [
            ("phones-tablets", "Phones & Tablets", "smartphone"),
            ("laptops-computers", "Laptops & Computers", "laptop_mac"),
            ("audio-headphones", "Audio & Headphones", "headphones"),
            ("cameras-gaming", "Cameras & Gaming", "photo_camera"),
        ],
        "attributes": [
            {
                "key": "storage",
                "label": "Storage",
                "field_type": "select",
                "options": ["64GB", "128GB", "256GB", "512GB", "1TB", "2TB", "N/A"],
                "sort_order": 1,
            },
            {
                "key": "ram",
                "label": "Memory (RAM)",
                "field_type": "select",
                "options": ["4GB", "8GB", "16GB", "32GB", "64GB", "N/A"],
                "sort_order": 2,
            },
            {
                "key": "model",
                "label": "Model",
                "field_type": "text",
                "sort_order": 3,
            },
            {
                "key": "warranty",
                "label": "Under Warranty",
                "field_type": "boolean",
                "sort_order": 4,
            },
        ],
    },
    {
        "slug": "furniture",
        "name": "Furniture",
        "icon": "chair",
        "sort_order": 2,
        "children": [
            ("sofas-chairs", "Sofas & Chairs", "weekend"),
            ("tables-desks", "Tables & Desks", "desk"),
            ("beds-mattresses", "Beds & Mattresses", "bed"),
            ("storage-shelving", "Storage & Shelving", "shelves"),
        ],
        "attributes": [
            {
                "key": "dimensions_cm",
                "label": "Dimensions (L×W×H)",
                "field_type": "text",
                "unit": "cm",
                "sort_order": 1,
            },
            {
                "key": "material",
                "label": "Material",
                "field_type": "select",
                "options": ["Solid Wood", "Engineered Wood", "Metal", "Fabric", "Leather", "Glass"],
                "sort_order": 2,
            },
            {"key": "color", "label": "Color", "field_type": "text", "sort_order": 3},
            {
                "key": "assembly_required",
                "label": "Assembly Required",
                "field_type": "boolean",
                "sort_order": 4,
            },
        ],
    },
    {
        "slug": "clothes",
        "name": "Clothes",
        "icon": "checkroom",
        "sort_order": 3,
        "children": [
            ("mens-fashion", "Men's Fashion", "man"),
            ("womens-fashion", "Women's Fashion", "woman"),
            ("shoes-sneakers", "Shoes & Sneakers", "hiking"),
            ("outerwear", "Jackets & Outerwear", "dry_cleaning"),
        ],
        "attributes": [
            {
                "key": "size",
                "label": "Size",
                "field_type": "select",
                "options": [
                    "XS",
                    "S",
                    "M",
                    "L",
                    "XL",
                    "XXL",
                    "US 7",
                    "US 8",
                    "US 9",
                    "US 10",
                    "US 11",
                    "One Size",
                ],
                "sort_order": 1,
            },
            {
                "key": "gender",
                "label": "Gender",
                "field_type": "select",
                "options": ["Men", "Women", "Unisex", "Kids"],
                "sort_order": 2,
            },
            {
                "key": "material",
                "label": "Fabric / Material",
                "field_type": "text",
                "sort_order": 3,
            },
            {"key": "color", "label": "Color", "field_type": "text", "sort_order": 4},
        ],
    },
    {
        "slug": "home-kitchen",
        "name": "Home & Kitchen",
        "icon": "kitchen",
        "sort_order": 4,
        "children": [
            ("appliances", "Kitchen Appliances", "coffee_maker"),
            ("cookware-dining", "Cookware & Dining", "restaurant"),
            ("lighting-decor", "Lighting & Decor", "light"),
            ("tools-garden", "Tools & Garden", "yard"),
        ],
        "attributes": [
            {"key": "material", "label": "Material", "field_type": "text", "sort_order": 1},
            {"key": "color", "label": "Color", "field_type": "text", "sort_order": 2},
            {
                "key": "power_watts",
                "label": "Power",
                "field_type": "number",
                "unit": "W",
                "sort_order": 3,
            },
            {
                "key": "dimensions_cm",
                "label": "Dimensions",
                "field_type": "text",
                "unit": "cm",
                "sort_order": 4,
            },
        ],
    },
    {
        "slug": "accessories",
        "name": "Accessories",
        "icon": "watch",
        "sort_order": 5,
        "children": [
            ("watches", "Watches", "watch"),
            ("bags-backpacks", "Bags & Backpacks", "backpack"),
            ("eyewear", "Sunglasses & Eyewear", "visibility"),
            ("wallets-jewelry", "Wallets & Jewelry", "diamond"),
        ],
        "attributes": [
            {
                "key": "material",
                "label": "Material",
                "field_type": "select",
                "options": ["Leather", "Stainless Steel", "Canvas", "Nylon", "Titanium", "Acetate"],
                "sort_order": 1,
            },
            {"key": "color", "label": "Color", "field_type": "text", "sort_order": 2},
            {
                "key": "gender",
                "label": "Style",
                "field_type": "select",
                "options": ["Unisex", "Men", "Women"],
                "sort_order": 3,
            },
        ],
    },
    {
        "slug": "sports",
        "name": "Sports",
        "icon": "fitness_center",
        "sort_order": 6,
        "children": [
            ("cycling", "Cycling", "pedal_bike"),
            ("fitness-gym", "Fitness & Gym", "fitness_center"),
            ("outdoor-camping", "Outdoor & Camping", "terrain"),
            ("racket-team", "Racket & Team Sports", "sports_tennis"),
        ],
        "attributes": [
            {"key": "size", "label": "Size / Frame", "field_type": "text", "sort_order": 1},
            {
                "key": "weight_kg",
                "label": "Weight",
                "field_type": "number",
                "unit": "kg",
                "sort_order": 2,
            },
            {
                "key": "skill_level",
                "label": "Level",
                "field_type": "select",
                "options": ["Beginner", "Intermediate", "Pro", "All Levels"],
                "sort_order": 3,
            },
        ],
    },
    {
        "slug": "vehicles",
        "name": "Vehicles",
        "icon": "directions_car",
        "sort_order": 7,
        "children": [
            ("cars", "Cars", "directions_car"),
            ("motorcycles", "Motorcycles & Scooters", "two_wheeler"),
            ("ebikes", "Electric Bikes", "electric_bike"),
            ("parts-tires", "Parts & Accessories", "build"),
        ],
        "attributes": [
            {"key": "year", "label": "Model Year", "field_type": "number", "sort_order": 1},
            {
                "key": "mileage_km",
                "label": "Mileage",
                "field_type": "number",
                "unit": "km",
                "sort_order": 2,
            },
            {
                "key": "transmission",
                "label": "Transmission",
                "field_type": "select",
                "options": ["Automatic", "Manual", "Single-Speed"],
                "sort_order": 3,
            },
            {
                "key": "fuel_type",
                "label": "Fuel Type",
                "field_type": "select",
                "options": ["Petrol", "Hybrid", "Electric", "Diesel"],
                "sort_order": 4,
            },
        ],
    },
    {
        "slug": "other",
        "name": "Other",
        "icon": "category",
        "sort_order": 8,
        "children": [
            ("musical-instruments", "Musical Instruments", "music_note"),
            ("books-media", "Books & Vinyl", "menu_book"),
            ("art-collectibles", "Art & Collectibles", "palette"),
            ("baby-kids", "Baby & Kids", "child_friendly"),
        ],
        "attributes": [
            {"key": "material", "label": "Material", "field_type": "text", "sort_order": 1},
            {
                "key": "age_group",
                "label": "Age Group",
                "field_type": "select",
                "options": ["All Ages", "Kids", "Adults"],
                "sort_order": 2,
            },
        ],
    },
]


def _unsplash(photo_id: str) -> tuple[str, str]:
    full = f"https://images.unsplash.com/photo-{photo_id}?auto=format&fit=crop&w=1200&q=80"
    thumb = f"https://images.unsplash.com/photo-{photo_id}?auto=format&fit=crop&w=480&q=75"
    return full, thumb


SEED_LISTINGS: list[dict[str, Any]] = [
    # --- ELECTRONICS (6) ---
    {
        "title": 'MacBook Pro 14" M3 Pro 18GB / 512GB Space Black',
        "description": "Barely used MacBook Pro 14-inch with M3 Pro chip, 18GB unified memory, and 512GB SSD. Battery cycle count is only 24 (100% health). Includes original MagSafe 3 charger, braided cable, and retail box. Happy to meet at a local coffee shop for full testing.",
        "cat": "electronics",
        "sub": "laptops-computers",
        "price": Decimal("1549.00"),
        "negotiable": True,
        "condition": "like_new",
        "brand": "Apple",
        "attributes": {
            "storage": "512GB",
            "ram": "16GB",
            "model": "MacBook Pro 14 M3 Pro",
            "warranty": True,
        },
        "photos": ["1517336714731-489689fd1ca8", "1611186871348-b1ce696e52c9"],
        "seller": "alex",
        "city_idx": 0,
    },
    {
        "title": "Sony WH-1000XM5 Wireless Noise Cancelling Headphones",
        "description": "Midnight Blue Sony WH-1000XM5 over-ear headphones in pristine condition. Industry-leading ANC, multipoint Bluetooth, 30-hour battery life. Comes with original hard carrying case, USB-C cable, and audio jack.",
        "cat": "electronics",
        "sub": "audio-headphones",
        "price": Decimal("245.00"),
        "negotiable": True,
        "condition": "like_new",
        "brand": "Sony",
        "attributes": {"storage": "N/A", "ram": "N/A", "model": "WH-1000XM5", "warranty": True},
        "photos": ["1505740420928-5e560c06d30e", "1583394838336-acd977736f90"],
        "seller": "alex",
        "city_idx": 0,
    },
    {
        "title": "iPhone 15 Pro 256GB Natural Titanium Unlocked",
        "description": "Factory unlocked iPhone 15 Pro in Natural Titanium. Kept in a MagSafe leather case with tempered glass screen protector since day one. Zero scratches on frame or display. Battery health 94%.",
        "cat": "electronics",
        "sub": "phones-tablets",
        "price": Decimal("780.00"),
        "negotiable": True,
        "condition": "used",
        "brand": "Apple",
        "attributes": {
            "storage": "256GB",
            "ram": "8GB",
            "model": "iPhone 15 Pro",
            "warranty": False,
        },
        "photos": ["1511707171634-5f897ff02aa9", "1592899677977-9c10ca588bbd"],
        "seller": "maya",
        "city_idx": 1,
    },
    {
        "title": "Fujifilm X-T30 II Mirrorless Camera + 18-55mm f/2.8-4 Lens",
        "description": "Compact APS-C mirrorless kit with classic film simulations. Shutter count under 3,200. Clean optics with UV filter installed, 2 batteries, dual charger, and Peak Design wrist strap.",
        "cat": "electronics",
        "sub": "cameras-gaming",
        "price": Decimal("920.00"),
        "negotiable": False,
        "condition": "like_new",
        "brand": "Fujifilm",
        "attributes": {"storage": "N/A", "ram": "N/A", "model": "X-T30 II", "warranty": False},
        "photos": ["1516035069371-29a1b244cc32", "1502920917128-1aa500764cbd"],
        "seller": "alex",
        "city_idx": 2,
    },
    {
        "title": "JBL Charge 5 Portable Waterproof Bluetooth Speaker",
        "description": "Deep bass portable Bluetooth speaker with IP67 waterproof & dustproof rating and built-in powerbank. Brand new sealed box — received as a corporate gift.",
        "cat": "electronics",
        "sub": "audio-headphones",
        "price": Decimal("125.00"),
        "negotiable": False,
        "condition": "new",
        "brand": "JBL",
        "attributes": {"storage": "N/A", "ram": "N/A", "model": "Charge 5", "warranty": True},
        "photos": ["1608043152269-423dbba4e7e1"],
        "seller": "sam",
        "city_idx": 3,
    },
    {
        "title": 'Dell UltraSharp 27" 4K USB-C Hub Monitor (U2723QE)',
        "description": "IPS Black 4K display with 90W USB-C power delivery, built-in KVM switch, and Ethernet port. No dead pixels, crisp color accuracy for coding or photo editing.",
        "cat": "electronics",
        "sub": "laptops-computers",
        "price": Decimal("390.00"),
        "negotiable": True,
        "condition": "used",
        "brand": "Dell",
        "attributes": {"storage": "N/A", "ram": "N/A", "model": "U2723QE", "warranty": False},
        "photos": ["1527443224154-c4a3942d3acf"],
        "seller": "maya",
        "city_idx": 4,
    },
    # --- FURNITURE (6) ---
    {
        "title": "Mid-Century Modern 3-Seater Olive Velvet Sofa",
        "description": "Solid walnut legs, removable cushion covers, and firm supportive seating. Smoke-free and pet-free apartment. Selling only because we are downsizing.",
        "cat": "furniture",
        "sub": "sofas-chairs",
        "price": Decimal("680.00"),
        "negotiable": True,
        "condition": "like_new",
        "brand": "Article",
        "size": "215×88×82 cm",
        "attributes": {
            "dimensions_cm": "215x88x82 cm",
            "material": "Fabric",
            "color": "Olive Green",
            "assembly_required": False,
        },
        "photos": ["1555041469-a586c61ea9bc", "1540574163026-643ea20ade25"],
        "seller": "lina",
        "city_idx": 2,
    },
    {
        "title": "Solid Oak Standing Desk — Dual Motor Electric (160×80 cm)",
        "description": "Smooth dual-motor sit/stand desk with 4 memory presets and real 3cm thick oiled oak desktop. Cable management tray and headphone hook included.",
        "cat": "furniture",
        "sub": "tables-desks",
        "price": Decimal("440.00"),
        "negotiable": True,
        "condition": "like_new",
        "brand": "Uplift",
        "size": "160×80 cm",
        "attributes": {
            "dimensions_cm": "160x80x120 cm",
            "material": "Solid Wood",
            "color": "Natural Oak",
            "assembly_required": True,
        },
        "photos": ["1518455027359-f3f8164ba6bd", "1497366216548-37526070297c"],
        "seller": "alex",
        "city_idx": 0,
    },
    {
        "title": "Herman Miller Aeron Ergonomic Office Chair (Size B)",
        "description": "Remastered Aeron Size B with PostureFit SL lumbar support, fully adjustable arms, and tilt limiter. Mesh is taut with zero tears.",
        "cat": "furniture",
        "sub": "sofas-chairs",
        "price": Decimal("620.00"),
        "negotiable": False,
        "condition": "used",
        "brand": "Herman Miller",
        "size": "Size B",
        "attributes": {
            "dimensions_cm": "68x68x104 cm",
            "material": "Metal",
            "color": "Graphite",
            "assembly_required": False,
        },
        "photos": ["1580480055273-228ff5388ef8"],
        "seller": "sam",
        "city_idx": 3,
    },
    {
        "title": "Scandinavian Solid Ash Dining Table for 6",
        "description": "Warm natural ash wood dining table with tapered legs and rounded corners. Minor surface character, freshly waxed. Legs detach in 5 minutes for easy SUV transport.",
        "cat": "furniture",
        "sub": "tables-desks",
        "price": Decimal("510.00"),
        "negotiable": True,
        "condition": "used",
        "brand": "West Elm",
        "size": "180×95×75 cm",
        "attributes": {
            "dimensions_cm": "180x95x75 cm",
            "material": "Solid Wood",
            "color": "Light Ash",
            "assembly_required": True,
        },
        "photos": ["1615066390971-03e4e1c36ddf"],
        "seller": "lina",
        "city_idx": 2,
    },
    {
        "title": "5-Tier Industrial Walnut & Black Steel Bookshelf",
        "description": "Sturdy open bookcase perfect for records, plants, and hardcover collections. Adjustable leveling feet. Assembled and ready for pickup.",
        "cat": "furniture",
        "sub": "storage-shelving",
        "price": Decimal("165.00"),
        "negotiable": True,
        "condition": "like_new",
        "brand": "CB2",
        "size": "180×90×35 cm",
        "attributes": {
            "dimensions_cm": "90x35x180 cm",
            "material": "Metal",
            "color": "Walnut / Matte Black",
            "assembly_required": False,
        },
        "photos": ["1594620302200-9a762244a156"],
        "seller": "lina",
        "city_idx": 5,
    },
    {
        "title": "Queen Solid Pine Platform Bed Frame with Slats",
        "description": "Minimalist Japanese-inspired low profile Queen bed frame. No box spring needed, silent center support beam, all hardware neatly bagged.",
        "cat": "furniture",
        "sub": "beds-mattresses",
        "price": Decimal("295.00"),
        "negotiable": True,
        "condition": "used",
        "brand": "Floyd",
        "size": "Queen (160×205 cm)",
        "attributes": {
            "dimensions_cm": "205x160x30 cm",
            "material": "Solid Wood",
            "color": "Natural Pine",
            "assembly_required": True,
        },
        "photos": ["1505693416388-ac5ce068fe85"],
        "seller": "maya",
        "city_idx": 1,
    },
    # --- CLOTHES (6) ---
    {
        "title": "Patagonia Better Sweater Quarter-Zip Fleece — Men's L",
        "description": "Classic heather grey quarter-zip fleece made from 100% recycled polyester. Worn twice indoors, zero pilling, fresh from a smoke-free home.",
        "cat": "clothes",
        "sub": "outerwear",
        "price": Decimal("85.00"),
        "negotiable": True,
        "condition": "like_new",
        "brand": "Patagonia",
        "size": "L",
        "attributes": {
            "size": "L",
            "gender": "Men",
            "material": "Recycled Polyester Fleece",
            "color": "Heather Grey",
        },
        "photos": ["1591047139829-d91aecb6caea"],
        "seller": "alex",
        "city_idx": 0,
    },
    {
        "title": "Nike Air Max 90 Running Sneakers — US 10 Deadstock",
        "description": "Brand new with tags and original box. Clean sail/emerald colorway, never tried on outdoors. Receipt available upon request.",
        "cat": "clothes",
        "sub": "shoes-sneakers",
        "price": Decimal("115.00"),
        "negotiable": False,
        "condition": "new",
        "brand": "Nike",
        "size": "US 10",
        "attributes": {
            "size": "US 10",
            "gender": "Unisex",
            "material": "Mesh & Suede",
            "color": "White / Teal",
        },
        "photos": ["1542291026-7eec264c27ff", "1560769629-975ec94e6a86"],
        "seller": "sam",
        "city_idx": 3,
    },
    {
        "title": "Organic Heavyweight Cotton Crewneck Tee Bundle (3-Pack) — M",
        "description": "Three brand new 240gsm organic cotton t-shirts in charcoal, ivory, and forest green. Soft garment-dyed finish.",
        "cat": "clothes",
        "sub": "mens-fashion",
        "price": Decimal("48.00"),
        "negotiable": False,
        "condition": "new",
        "brand": "Everlane",
        "size": "M",
        "attributes": {
            "size": "M",
            "gender": "Unisex",
            "material": "100% Organic Cotton",
            "color": "Multi",
        },
        "photos": ["1521572163474-6864f9cf17ab"],
        "seller": "maya",
        "city_idx": 1,
    },
    {
        "title": "Tailored Wool Blend Camel Trench Coat — Women's S",
        "description": "Structured double-breasted camel overcoat with belt and deep pockets. Dry-cleaned and ready for autumn/winter.",
        "cat": "clothes",
        "sub": "womens-fashion",
        "price": Decimal("140.00"),
        "negotiable": True,
        "condition": "like_new",
        "brand": "COS",
        "size": "S",
        "attributes": {
            "size": "S",
            "gender": "Women",
            "material": "70% Wool / 30% Recycled Poly",
            "color": "Camel",
        },
        "photos": ["1539533018447-63fcce2678e3"],
        "seller": "lina",
        "city_idx": 6,
    },
    {
        "title": "Vintage Levi's 501 Selvedge Denim Jacket — Size L",
        "description": "Classic medium-wash heavyweight selvedge trucker jacket with natural fade and solid brass buttons. Zero rips or stains.",
        "cat": "clothes",
        "sub": "outerwear",
        "price": Decimal("72.00"),
        "negotiable": True,
        "condition": "used",
        "brand": "Levi's",
        "size": "L",
        "attributes": {
            "size": "L",
            "gender": "Unisex",
            "material": "100% Cotton Denim",
            "color": "Indigo Blue",
        },
        "photos": ["1576995853123-5a10305d93c0"],
        "seller": "maya",
        "city_idx": 7,
    },
    {
        "title": "Blundstone 500 Chelsea Leather Boots — US 9",
        "description": "Stout brown full-grain weatherproof leather Chelsea boots. Broken in nicely with plenty of Vibram tread left.",
        "cat": "clothes",
        "sub": "shoes-sneakers",
        "price": Decimal("125.00"),
        "negotiable": True,
        "condition": "used",
        "brand": "Blundstone",
        "size": "US 9",
        "attributes": {
            "size": "US 9",
            "gender": "Unisex",
            "material": "Full-Grain Leather",
            "color": "Stout Brown",
        },
        "photos": ["1608256246200-53e635b5b65f"],
        "seller": "alex",
        "city_idx": 2,
    },
    # --- HOME & KITCHEN (6) ---
    {
        "title": "Breville Barista Express Espresso Machine + Accessories",
        "description": "Built-in conical burr grinder, stainless steel steam wand, pressure gauge. Descaled monthly with filtered water. Includes bottomless portafilter, WDT tool, and knock box.",
        "cat": "home-kitchen",
        "sub": "appliances",
        "price": Decimal("465.00"),
        "negotiable": True,
        "condition": "like_new",
        "brand": "Breville",
        "attributes": {
            "material": "Brushed Stainless Steel",
            "color": "Silver",
            "power_watts": 1600,
            "dimensions_cm": "34x32x40 cm",
        },
        "photos": ["1517668808822-9ebb02f2a0e6", "1495474472287-4d71bcdd2085"],
        "seller": "lina",
        "city_idx": 2,
    },
    {
        "title": "Le Creuset 5.5 Qt Enameled Cast Iron Dutch Oven — Deep Teal",
        "description": "Iconic French enameled cast iron pot ideal for sourdough baking, stews, and braising. Clean interior enamel with stainless steel knob.",
        "cat": "home-kitchen",
        "sub": "cookware-dining",
        "price": Decimal("240.00"),
        "negotiable": True,
        "condition": "like_new",
        "brand": "Le Creuset",
        "attributes": {
            "material": "Enameled Cast Iron",
            "color": "Deep Teal",
            "dimensions_cm": "26x26x17 cm",
        },
        "photos": ["1584990347449-a69e4f5843f2"],
        "seller": "lina",
        "city_idx": 2,
    },
    {
        "title": "Artisan Stoneware Pour-Over Coffee Mug Set (4 pcs)",
        "description": "Wheel-thrown speckled ceramic mugs with matte glaze, dishwasher & microwave safe. 350 ml capacity each.",
        "cat": "home-kitchen",
        "sub": "cookware-dining",
        "price": Decimal("42.00"),
        "negotiable": False,
        "condition": "new",
        "brand": "Hasami",
        "attributes": {
            "material": "Stoneware Ceramic",
            "color": "Speckled Sand",
            "dimensions_cm": "9x9x10 cm",
        },
        "photos": ["1514228742587-6b1558fcf93a"],
        "seller": "lina",
        "city_idx": 1,
    },
    {
        "title": "Architect Matte Brass & Linen Floor Lamp with Warm LED",
        "description": "Minimalist reading floor lamp with weighted marble base and dimmable 2700K LED bulb included. Adds warm glow to any living room corner.",
        "cat": "home-kitchen",
        "sub": "lighting-decor",
        "price": Decimal("95.00"),
        "negotiable": True,
        "condition": "like_new",
        "brand": "Muji",
        "attributes": {
            "material": "Brass & Linen",
            "color": "Warm Brass",
            "power_watts": 12,
            "dimensions_cm": "30x30x165 cm",
        },
        "photos": ["1507473885765-e6ed057f782c"],
        "seller": "maya",
        "city_idx": 5,
    },
    {
        "title": "Dyson V11 Torque Drive Cordless Stick Vacuum",
        "description": "Strong suction with LCD runtime screen, 3 cleaning modes, wall dock, and 5 attachment heads. Filter freshly washed and battery holds 45+ mins on Eco.",
        "cat": "home-kitchen",
        "sub": "appliances",
        "price": Decimal("285.00"),
        "negotiable": True,
        "condition": "used",
        "brand": "Dyson",
        "attributes": {"material": "ABS / Aluminum", "color": "Nickel / Blue", "power_watts": 545},
        "photos": ["1558317374-067fb5f30001"],
        "seller": "alex",
        "city_idx": 0,
    },
    {
        "title": "DeWalt 20V MAX Brushless Cordless Drill & Impact Driver Kit",
        "description": "Includes drill, impact driver, two 5.0Ah XR batteries, fast charger, and canvas contractor bag. Used for a single home shelving project.",
        "cat": "home-kitchen",
        "sub": "tools-garden",
        "price": Decimal("185.00"),
        "negotiable": True,
        "condition": "like_new",
        "brand": "DeWalt",
        "attributes": {"material": "Steel / Composite", "color": "Yellow / Black"},
        "photos": ["1504148455328-c376907d081c"],
        "seller": "sam",
        "city_idx": 3,
    },
    # --- ACCESSORIES (6) ---
    {
        "title": "Seiko Presage Cocktail Time Automatic Watch (SRPB43)",
        "description": "Stunning ice-blue sunburst dial, 4R35 automatic movement with exhibition caseback. Comes on supple brown calfskin strap plus original bracelet and box.",
        "cat": "accessories",
        "sub": "watches",
        "price": Decimal("295.00"),
        "negotiable": True,
        "condition": "like_new",
        "brand": "Seiko",
        "attributes": {
            "material": "Stainless Steel",
            "color": "Ice Blue / Silver",
            "gender": "Unisex",
        },
        "photos": ["1523275335684-37898b6baf30", "1524805444758-089113d48a6d"],
        "seller": "alex",
        "city_idx": 0,
    },
    {
        "title": "Peak Design Everyday Backpack 20L V2 — Charcoal",
        "description": 'Weatherproof recycled nylon camera/commuter backpack with magnetic MagLatch, dual side access, 3 FlexFold dividers, and 16" laptop sleeve.',
        "cat": "accessories",
        "sub": "bags-backpacks",
        "price": Decimal("175.00"),
        "negotiable": True,
        "condition": "like_new",
        "brand": "Peak Design",
        "attributes": {"material": "Nylon", "color": "Charcoal", "gender": "Unisex"},
        "photos": ["1553062407-98eeb64c6a62"],
        "seller": "maya",
        "city_idx": 1,
    },
    {
        "title": "Ray-Ban Clubmaster Classic Polarized Sunglasses",
        "description": "Tortoise/gold frame with G-15 green polarized glass lenses. Authentic Italian made, zero scratches, includes leather case and cloth.",
        "cat": "accessories",
        "sub": "eyewear",
        "price": Decimal("110.00"),
        "negotiable": False,
        "condition": "like_new",
        "brand": "Ray-Ban",
        "attributes": {"material": "Acetate", "color": "Tortoise / Gold", "gender": "Unisex"},
        "photos": ["1511499767150-a48a237f0083"],
        "seller": "lina",
        "city_idx": 4,
    },
    {
        "title": "Bellroy Hide & Seek RFID Slim Leather Wallet",
        "description": "Brand new caramel vegetable-tanned leather bifold with hidden bill compartment and RFID shielding. Still in gift sleeve.",
        "cat": "accessories",
        "sub": "wallets-jewelry",
        "price": Decimal("62.00"),
        "negotiable": False,
        "condition": "new",
        "brand": "Bellroy",
        "attributes": {"material": "Leather", "color": "Caramel", "gender": "Unisex"},
        "photos": ["1627123424574-724758594e93"],
        "seller": "sam",
        "city_idx": 3,
    },
    {
        "title": "Filson Rugged Twill Briefcase — Otter Green",
        "description": "Built-for-life waxed canvas and bridle leather messenger briefcase made in USA. Freshly conditioned leather straps.",
        "cat": "accessories",
        "sub": "bags-backpacks",
        "price": Decimal("230.00"),
        "negotiable": True,
        "condition": "used",
        "brand": "Filson",
        "attributes": {"material": "Canvas", "color": "Otter Green", "gender": "Unisex"},
        "photos": ["1548036328-c9fa89d128fa"],
        "seller": "alex",
        "city_idx": 2,
    },
    {
        "title": "Garmin Forerunner 265 GPS AMOLED Running Watch",
        "description": "Lightweight multisport GPS watch with bright AMOLED touchscreen, dual-band GPS, training readiness, and 13-day battery life.",
        "cat": "accessories",
        "sub": "watches",
        "price": Decimal("320.00"),
        "negotiable": True,
        "condition": "like_new",
        "brand": "Garmin",
        "attributes": {"material": "Titanium", "color": "Black / Aqua", "gender": "Unisex"},
        "photos": ["1508685096489-7aacd43bd3b1"],
        "seller": "maya",
        "city_idx": 6,
    },
    # --- SPORTS (6) ---
    {
        "title": "Specialized Sirrus X 4.0 Hybrid Gravel Bike — Frame L",
        "description": "Lightweight aluminum frame with Future Shock 1.5 suspension, Shimano Deore 1x10 drivetrain, hydraulic disc brakes. Recently tuned at local bike shop.",
        "cat": "sports",
        "sub": "cycling",
        "price": Decimal("890.00"),
        "negotiable": True,
        "condition": "like_new",
        "brand": "Specialized",
        "size": "Large (56cm)",
        "attributes": {"size": "Large (56cm)", "weight_kg": 10.6, "skill_level": "Intermediate"},
        "photos": ["1485965120184-e220f721d03e", "1532298229144-0ec0c57515c7"],
        "seller": "sam",
        "city_idx": 3,
    },
    {
        "title": "Bowflex SelectTech 552 Adjustable Dumbbells (Pair, 5–52.5 lbs)",
        "description": "Space-saving dial-adjust dumbbells replacing 15 sets of weights. Smooth locking mechanism, includes original cradle trays.",
        "cat": "sports",
        "sub": "fitness-gym",
        "price": Decimal("275.00"),
        "negotiable": True,
        "condition": "used",
        "brand": "Bowflex",
        "attributes": {"size": "Pair", "weight_kg": 48, "skill_level": "All Levels"},
        "photos": ["1517836357463-d25dfeac3438"],
        "seller": "alex",
        "city_idx": 0,
    },
    {
        "title": "Manduka PRO 6mm Non-Slip Yoga Mat + Cork Blocks",
        "description": "High-density cushioning yoga mat in deep sage plus two solid Portuguese cork blocks and cotton carry strap. Sanitized and barely used.",
        "cat": "sports",
        "sub": "fitness-gym",
        "price": Decimal("92.00"),
        "negotiable": False,
        "condition": "like_new",
        "brand": "Manduka",
        "size": "180×66 cm",
        "attributes": {"size": "180x66 cm", "weight_kg": 3.4, "skill_level": "All Levels"},
        "photos": ["1544367567-0f2fcb009e0b"],
        "seller": "lina",
        "city_idx": 2,
    },
    {
        "title": "REI Half Dome SL 2+ Backpacking Tent with Footprint",
        "description": "Ultralight 3-season 2-person tent with dual vestibules, aluminum poles, rainfly, stakes, and matching ground footprint. Used on 3 dry-weather trips.",
        "cat": "sports",
        "sub": "outdoor-camping",
        "price": Decimal("210.00"),
        "negotiable": True,
        "condition": "used",
        "brand": "REI Co-op",
        "size": "2-Person",
        "attributes": {"size": "2-Person", "weight_kg": 2.1, "skill_level": "Intermediate"},
        "photos": ["1504280390367-361c6d9f38f4"],
        "seller": "sam",
        "city_idx": 3,
    },
    {
        "title": "Wilson Blade 98 v9 Tennis Racket (Grip 4 3/8)",
        "description": "Freshly strung with Luxilon ALU Power at 52 lbs. Minimal bumper rash, brand new Wilson Pro overgrip applied.",
        "cat": "sports",
        "sub": "racket-team",
        "price": Decimal("165.00"),
        "negotiable": True,
        "condition": "like_new",
        "brand": "Wilson",
        "size": "4 3/8 (L3)",
        "attributes": {"size": "4 3/8", "weight_kg": 0.31, "skill_level": "Intermediate"},
        "photos": ["1554068865-24cecd4e34b8"],
        "seller": "maya",
        "city_idx": 7,
    },
    {
        "title": "Hydro Flask 32 oz Wide Mouth Insulated Bottle — Pine",
        "description": "Brand new TempShield stainless steel insulated bottle with Flex Cap. Keeps ice water cold 24h.",
        "cat": "sports",
        "sub": "outdoor-camping",
        "price": Decimal("32.00"),
        "negotiable": False,
        "condition": "new",
        "brand": "Hydro Flask",
        "size": "32 oz",
        "attributes": {"size": "32 oz", "weight_kg": 0.45, "skill_level": "All Levels"},
        "photos": ["1602143407151-7111542de6e8"],
        "seller": "lina",
        "city_idx": 1,
    },
    # --- VEHICLES (6) ---
    {
        "title": "2021 Mazda CX-5 Touring AWD — Clean Title, 42k km",
        "description": "Single-owner Mazda CX-5 in Soul Red Crystal with leatherette heated seats, Apple CarPlay/Android Auto, adaptive cruise control, and full dealer maintenance records. New Michelin CrossClimate2 tires.",
        "cat": "vehicles",
        "sub": "cars",
        "price": Decimal("21900.00"),
        "negotiable": True,
        "condition": "used",
        "brand": "Mazda",
        "attributes": {
            "year": 2021,
            "mileage_km": 42500,
            "transmission": "Automatic",
            "fuel_type": "Petrol",
        },
        "photos": ["1549317661-bd32c8ce0db2", "1494976388531-d1058494cdd8"],
        "seller": "sam",
        "city_idx": 3,
    },
    {
        "title": "2022 Toyota Corolla Hybrid LE — 52 MPG, 31k km",
        "description": "Ultra-reliable commuter hybrid with clean Carfax, lane tracing assist, backup camera, and keyless entry. Garage kept, non-smoker.",
        "cat": "vehicles",
        "sub": "cars",
        "price": Decimal("19400.00"),
        "negotiable": True,
        "condition": "used",
        "brand": "Toyota",
        "attributes": {
            "year": 2022,
            "mileage_km": 31200,
            "transmission": "Automatic",
            "fuel_type": "Hybrid",
        },
        "photos": ["1590362891991-f776e747a588"],
        "seller": "sam",
        "city_idx": 0,
    },
    {
        "title": "2023 Vespa Primavera 150 Scooter — Matte Sage",
        "description": "Mint condition 150cc Vespa with only 1,450 km. Fuel-injected, ABS front brake, under-seat helmet storage, and matching color top case.",
        "cat": "vehicles",
        "sub": "motorcycles",
        "price": Decimal("4350.00"),
        "negotiable": True,
        "condition": "like_new",
        "brand": "Vespa",
        "attributes": {
            "year": 2023,
            "mileage_km": 1450,
            "transmission": "Automatic",
            "fuel_type": "Petrol",
        },
        "photos": ["1558981403-c5f9899a28bc"],
        "seller": "sam",
        "city_idx": 4,
    },
    {
        "title": "VanMoof / Aventon Level.2 Commuter Electric Bike (750W)",
        "description": "Torque-sensor commuter e-bike with 95 km range, integrated lights, fenders, rear rack, and hydraulic disc brakes. Only 380 km on odometer; charger + U-lock included.",
        "cat": "vehicles",
        "sub": "ebikes",
        "price": Decimal("1280.00"),
        "negotiable": True,
        "condition": "like_new",
        "brand": "Aventon",
        "attributes": {
            "year": 2024,
            "mileage_km": 380,
            "transmission": "Manual",
            "fuel_type": "Electric",
        },
        "photos": ["1571068316344-75bc76f77890"],
        "seller": "alex",
        "city_idx": 1,
    },
    {
        "title": "2020 Honda Rebel 500 ABS Cruiser Motorcycle",
        "description": "Beginner-friendly parallel twin cruiser with low seat height, ABS, LED lighting, and Vance & Hines slip-on exhaust. Fresh oil change and chain lube.",
        "cat": "vehicles",
        "sub": "motorcycles",
        "price": Decimal("5150.00"),
        "negotiable": True,
        "condition": "used",
        "brand": "Honda",
        "attributes": {
            "year": 2020,
            "mileage_km": 6800,
            "transmission": "Manual",
            "fuel_type": "Petrol",
        },
        "photos": ["1558981806-ec527fa84c39"],
        "seller": "sam",
        "city_idx": 3,
    },
    {
        "title": "Thule Motion XT L Rooftop Cargo Box — Gloss Black",
        "description": "16 cu ft aerodynamic roof cargo box with dual-side opening and SlideLock security. Fits most crossbars; includes 2 keys.",
        "cat": "vehicles",
        "sub": "parts-tires",
        "price": Decimal("520.00"),
        "negotiable": False,
        "condition": "like_new",
        "brand": "Thule",
        "attributes": {
            "year": 2023,
            "mileage_km": 0,
            "transmission": "Single-Speed",
            "fuel_type": "Electric",
        },
        "photos": ["1533473359331-0135ef1b58bf"],
        "seller": "sam",
        "city_idx": 2,
    },
    # --- OTHER (6) ---
    {
        "title": "Fender Player Stratocaster Electric Guitar — Polar White",
        "description": "Made in Mexico Fender Stratocaster with maple fretboard, Alnico V single-coil pickups, and professional setup with 10-46 strings. Includes padded gig bag.",
        "cat": "other",
        "sub": "musical-instruments",
        "price": Decimal("640.00"),
        "negotiable": True,
        "condition": "like_new",
        "brand": "Fender",
        "attributes": {"material": "Alder / Maple", "age_group": "All Ages"},
        "photos": ["1510915361894-db8b60106cb1"],
        "seller": "alex",
        "city_idx": 0,
    },
    {
        "title": "Audio-Technica AT-LP120XUSB Direct-Drive Turntable + 12 Jazz LPs",
        "description": "Direct-drive vinyl record player with built-in phono preamp, AT-VM95E cartridge, and dust cover. Bundled with 12 classic Blue Note jazz vinyl records.",
        "cat": "other",
        "sub": "books-media",
        "price": Decimal("290.00"),
        "negotiable": True,
        "condition": "like_new",
        "brand": "Audio-Technica",
        "attributes": {"material": "Aluminum / Vinyl", "age_group": "Adults"},
        "photos": ["1539375665275-f9de415ef9ac"],
        "seller": "maya",
        "city_idx": 7,
    },
    {
        "title": "Original Framed Coastal Landscape Acrylic Painting (60×80 cm)",
        "description": "Hand-painted textured acrylic on stretched linen canvas in a solid oak float frame. Signed by local Pacific Northwest artist.",
        "cat": "other",
        "sub": "art-collectibles",
        "price": Decimal("195.00"),
        "negotiable": True,
        "condition": "new",
        "brand": "Studio Local",
        "attributes": {"material": "Linen Canvas & Oak", "age_group": "All Ages"},
        "photos": ["1579783902614-a3fb3927b6a5"],
        "seller": "lina",
        "city_idx": 2,
    },
    {
        "title": "UPPAbaby Vista V2 Stroller with Bassinet & Rain Shield",
        "description": "Smooth all-wheel suspension stroller in Gregory Blue Melange. Includes toddler seat, sleep-rated bassinet, bug net, and rain cover. Thoroughly steam-cleaned.",
        "cat": "other",
        "sub": "baby-kids",
        "price": Decimal("540.00"),
        "negotiable": True,
        "condition": "used",
        "brand": "UPPAbaby",
        "attributes": {"material": "Aluminum / Performance Fabric", "age_group": "Kids"},
        "photos": ["1519689680058-324335c77eba"],
        "seller": "lina",
        "city_idx": 5,
    },
    {
        "title": "Yamaha P-125 88-Key Weighted Digital Piano + Wooden Stand",
        "description": "Graded Hammer Standard 88-key digital piano with realistic acoustic grand tone, matching wooden furniture stand, sustain pedal, and bench.",
        "cat": "other",
        "sub": "musical-instruments",
        "price": Decimal("495.00"),
        "negotiable": True,
        "condition": "like_new",
        "brand": "Yamaha",
        "attributes": {"material": "Composite / Wood Stand", "age_group": "All Ages"},
        "photos": ["1520523839897-bd0b52f945a0"],
        "seller": "alex",
        "city_idx": 6,
    },
    {
        "title": "Curated Design & Architecture Coffee Table Book Bundle (6 Books)",
        "description": "Hardcover editions from Phaidon and Taschen covering Dieter Rams, Scandinavian interiors, and mid-century architecture. Crisp dust jackets.",
        "cat": "other",
        "sub": "books-media",
        "price": Decimal("110.00"),
        "negotiable": False,
        "condition": "like_new",
        "brand": "Phaidon",
        "attributes": {"material": "Hardcover Paper", "age_group": "Adults"},
        "photos": ["1512820790803-83ca734da794"],
        "seller": "maya",
        "city_idx": 4,
    },
]


async def seed_database(db: AsyncSession) -> None:
    # 1. Seed Users (idempotent by email)
    user_specs: list[dict[str, Any]] = [
        {
            "key": "admin",
            "email": "admin@bazaar.demo",
            "pw": "Admin1234!",
            "full_name": "Bazaar Admin",
            "phone": "+1-512-555-0100",
            "city": "Austin",
            "bio": "Bazaar Trust, Safety & Marketplace Operations.",
            "role": "admin",
            "verified_seller": True,
            "avatar": "https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=256&q=80",
        },
        {
            "key": "alex",
            "email": "alex.seller@bazaar.demo",
            "pw": "Demo1234!",
            "full_name": "Alex Rivera",
            "phone": "+1-512-555-0142",
            "city": "Austin",
            "bio": "Tech enthusiast & cyclist selling well-cared-for gear. Quick replies and flexible local meetups.",
            "role": "user",
            "verified_seller": True,
            "avatar": "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=256&q=80",
        },
        {
            "key": "maya",
            "email": "maya.buyer@bazaar.demo",
            "pw": "Demo1234!",
            "full_name": "Maya Chen",
            "phone": "+1-206-555-0188",
            "city": "Seattle",
            "bio": "Product designer clearing out studio equipment, vinyl records, and wardrobe favorites.",
            "role": "user",
            "verified_seller": False,
            "avatar": "https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=256&q=80",
        },
        {
            "key": "sam",
            "email": "sam.motors@bazaar.demo",
            "pw": "Demo1234!",
            "full_name": "Samir Okafor",
            "phone": "+1-303-555-0164",
            "city": "Denver",
            "bio": "Outdoor athlete & vehicle hobbyist. Clean titles, maintenance logs, honest descriptions.",
            "role": "user",
            "verified_seller": True,
            "avatar": "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=256&q=80",
        },
        {
            "key": "lina",
            "email": "lina.home@bazaar.demo",
            "pw": "Demo1234!",
            "full_name": "Lina Al-Mansoor",
            "phone": "+1-503-555-0129",
            "city": "Portland",
            "bio": "Interior stylist offering curated mid-century furniture, kitchenware, and home decor.",
            "role": "user",
            "verified_seller": True,
            "avatar": "https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=256&q=80",
        },
    ]

    users: dict[str, User] = {}
    for spec in user_specs:
        existing = (
            await db.execute(select(User).where(User.email == spec["email"]))
        ).scalar_one_or_none()
        if existing is None:
            user = User(
                email=spec["email"],
                password_hash=hash_password(spec["pw"]),
                full_name=spec["full_name"],
                phone=spec["phone"],
                city=spec["city"],
                bio=spec["bio"],
                role=spec["role"],
                is_verified_email=True,
                is_verified_seller=spec["verified_seller"],
                avatar_url=spec["avatar"],
            )
            db.add(user)
            await db.flush()
            users[spec["key"]] = user
        else:
            users[spec["key"]] = existing

    # 2. Seed Categories & Category Attributes (idempotent by slug)
    categories_by_slug: dict[str, Category] = {}
    for root_spec in CATEGORY_TREE:
        root = (
            await db.execute(select(Category).where(Category.slug == root_spec["slug"]))
        ).scalar_one_or_none()
        if root is None:
            root = Category(
                slug=root_spec["slug"],
                name=root_spec["name"],
                icon=root_spec["icon"],
                sort_order=root_spec["sort_order"],
                is_active=True,
            )
            db.add(root)
            await db.flush()
        categories_by_slug[root.slug] = root

        for idx, (sub_slug, sub_name, sub_icon) in enumerate(root_spec["children"], start=1):
            sub = (
                await db.execute(select(Category).where(Category.slug == sub_slug))
            ).scalar_one_or_none()
            if sub is None:
                sub = Category(
                    parent_id=root.id,
                    slug=sub_slug,
                    name=sub_name,
                    icon=sub_icon,
                    sort_order=idx,
                    is_active=True,
                )
                db.add(sub)
                await db.flush()
            categories_by_slug[sub.slug] = sub

        for attr_spec in root_spec["attributes"]:
            existing_attr = (
                await db.execute(
                    select(CategoryAttribute).where(
                        CategoryAttribute.category_id == root.id,
                        CategoryAttribute.key == attr_spec["key"],
                    )
                )
            ).scalar_one_or_none()
            if existing_attr is None:
                db.add(
                    CategoryAttribute(
                        category_id=root.id,
                        key=attr_spec["key"],
                        label=attr_spec["label"],
                        field_type=attr_spec["field_type"],
                        options=attr_spec.get("options"),
                        unit=attr_spec.get("unit"),
                        is_required=False,
                        is_filterable=True,
                        sort_order=attr_spec.get("sort_order", 0),
                    )
                )

    await db.flush()

    # 3. Seed 48 Listings (idempotent if listings already exist)
    existing_count = int((await db.scalar(select(func.count(Listing.id)))) or 0)
    if existing_count >= 40:
        await db.commit()
        return

    now = datetime.now(UTC)
    created_listings: list[Listing] = []
    for idx, item in enumerate(SEED_LISTINGS):
        seller = users[item["seller"]]
        root_cat = categories_by_slug[item["cat"]]
        sub_cat = categories_by_slug[item["sub"]]
        city, region, lat, lng = CITIES[item["city_idx"]]
        created_at = now - timedelta(hours=idx * 5 + 2)
        # Mark two items sold to seed realistic post-sale reviews
        status = "sold" if idx in (5, 11) else "active"

        listing = Listing(
            seller_id=seller.id,
            category_id=root_cat.id,
            subcategory_id=sub_cat.id,
            title=item["title"],
            description=item["description"],
            price=item["price"],
            currency="USD",
            negotiable=item["negotiable"],
            condition=item["condition"],
            quantity=1,
            brand=item.get("brand"),
            size=item.get("size"),
            attributes=item.get("attributes", {}),
            city=city,
            region=region,
            lat=lat,
            lng=lng,
            contact_name=seller.full_name,
            contact_phone=seller.phone,
            whatsapp_handle=seller.phone,
            telegram_handle=f"@{item['seller']}_bazaar",
            preferred_contact="chat" if idx % 2 == 0 else "whatsapp",
            status=status,
            views_count=18 + (idx * 7) % 140,
            created_at=created_at,
            updated_at=created_at,
            expires_at=created_at + timedelta(days=60),
        )
        db.add(listing)
        await db.flush()

        for p_idx, photo_id in enumerate(item["photos"]):
            full_url, thumb_url = _unsplash(photo_id)
            db.add(
                ListingImage(
                    listing_id=listing.id,
                    uploader_id=seller.id,
                    storage_key=f"seed/unsplash/{photo_id}.jpg",
                    thumbnail_key=f"seed/unsplash/{photo_id}_thumb.jpg",
                    url=full_url,
                    thumbnail_url=thumb_url,
                    width=1200,
                    height=900,
                    size_bytes=180_000,
                    content_type="image/jpeg",
                    sort_order=p_idx,
                    is_cover=(p_idx == 0),
                )
            )
        created_listings.append(listing)

    await db.flush()

    # 4. Seed realistic conversations, messages, reviews, favorites, saved searches, & 1 report
    alex = users["alex"]
    maya = users["maya"]
    lina = users["lina"]
    sam = users["sam"]

    # Active chat 1: Maya interested in Alex's MacBook Pro
    macbook = created_listings[0]
    conv1 = Conversation(
        listing_id=macbook.id,
        buyer_id=maya.id,
        seller_id=alex.id,
        last_message_at=now - timedelta(minutes=18),
        last_message_preview="Yes! Available today after 4pm near downtown.",
        buyer_unread_count=1,
        seller_unread_count=0,
    )
    db.add(conv1)
    await db.flush()
    db.add_all(
        [
            Message(
                conversation_id=conv1.id,
                sender_id=maya.id,
                message_type="text",
                body="Hi Alex! Is the MacBook Pro still available?",
                status="read",
                created_at=now - timedelta(hours=2),
                delivered_at=now - timedelta(hours=2),
                read_at=now - timedelta(hours=1, minutes=50),
            ),
            Message(
                conversation_id=conv1.id,
                sender_id=maya.id,
                message_type="offer",
                body="Would you accept $1,450 cash today?",
                offer_amount=Decimal("1450.00"),
                status="read",
                created_at=now - timedelta(hours=1, minutes=55),
                delivered_at=now - timedelta(hours=1, minutes=55),
                read_at=now - timedelta(hours=1, minutes=50),
            ),
            Message(
                conversation_id=conv1.id,
                sender_id=alex.id,
                message_type="text",
                body="Yes! Available today after 4pm near downtown. $1,475 works for me!",
                status="delivered",
                created_at=now - timedelta(minutes=18),
                delivered_at=now - timedelta(minutes=18),
            ),
        ]
    )

    # Active chat 2: Alex interested in Lina's Breville Espresso Machine
    espresso = created_listings[18]
    conv2 = Conversation(
        listing_id=espresso.id,
        buyer_id=alex.id,
        seller_id=lina.id,
        last_message_at=now - timedelta(hours=4),
        last_message_preview="Does it come with the bottomless portafilter too?",
        buyer_unread_count=0,
        seller_unread_count=1,
    )
    db.add(conv2)
    await db.flush()
    db.add(
        Message(
            conversation_id=conv2.id,
            sender_id=alex.id,
            message_type="text",
            body="Hi Lina, does it come with the bottomless portafilter too?",
            status="delivered",
            created_at=now - timedelta(hours=4),
            delivered_at=now - timedelta(hours=4),
        )
    )

    # Completed sales + seller reviews
    sold_monitor = created_listings[5]  # seller = maya
    conv_sold_1 = Conversation(
        listing_id=sold_monitor.id,
        buyer_id=alex.id,
        seller_id=maya.id,
        last_message_at=now - timedelta(days=2),
        last_message_preview="Thanks Maya, the monitor looks crisp!",
    )
    db.add(conv_sold_1)

    sold_bed = created_listings[11]  # seller = maya
    conv_sold_2 = Conversation(
        listing_id=sold_bed.id,
        buyer_id=sam.id,
        seller_id=maya.id,
        last_message_at=now - timedelta(days=5),
        last_message_preview="Great meetup, super easy pickup.",
    )
    db.add(conv_sold_2)
    await db.flush()

    db.add_all(
        [
            Review(
                listing_id=sold_monitor.id,
                reviewer_id=alex.id,
                seller_id=maya.id,
                rating=5,
                comment="Super responsive seller! Monitor was spotless and tested great in person.",
            ),
            Review(
                listing_id=sold_bed.id,
                reviewer_id=sam.id,
                seller_id=maya.id,
                rating=5,
                comment="Everything disassembled neatly with hardware labeled. Smooth transaction.",
            ),
        ]
    )
    maya.rating_avg = 5.0
    maya.rating_count = 2
    alex.rating_avg = 4.9
    alex.rating_count = 14
    sam.rating_avg = 4.8
    sam.rating_count = 9
    lina.rating_avg = 4.95
    lina.rating_count = 11

    # Favorites & Saved Searches for Maya
    for fav_idx in (0, 1, 6, 18, 24):
        db.add(Favorite(user_id=maya.id, listing_id=created_listings[fav_idx].id))

    db.add(
        SavedSearch(
            user_id=maya.id,
            name="Apple Laptops under $1,700",
            query_params={
                "q": "MacBook",
                "category_slug": "electronics",
                "price_max": 1700,
            },
            alerts_enabled=True,
        )
    )

    # Sample open report for Admin Moderation Queue demo
    db.add(
        Report(
            reporter_id=maya.id,
            target_type="listing",
            target_listing_id=created_listings[4].id,
            target_user_id=sam.id,
            reason="wrong_category",
            details="Demo report so administrators can test the moderation review workflow.",
            status="open",
        )
    )

    await db.commit()


async def main() -> None:
    async with AsyncSessionLocal() as db:
        await seed_database(db)
    print(
        "Seed complete: 5 users, 8 categories (+32 subcategories), 48 listings, conversations & reviews."
    )


if __name__ == "__main__":
    asyncio.run(main())

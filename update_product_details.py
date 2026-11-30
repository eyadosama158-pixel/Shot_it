import os

path = r'C:\ShotITApp\lib\presentation\screens\product_details\product_details_screen.dart'
with open(path, 'r', encoding='utf-8') as f:
    content = f.read()

target1 = "import 'package:flutter/material.dart';"
repl1 = "import 'package:flutter/material.dart';\nimport 'package:go_router/go_router.dart';\nimport 'package:shot_it/presentation/widgets/product_image_placeholder.dart';"
if target1 in content and "package:go_router/go_router.dart" not in content:
    content = content.replace(target1, repl1, 1)

content = content.replace("child: const ProductImagePlaceholder(", "child: ProductImagePlaceholder(")

with open(path, 'w', encoding='utf-8') as f:
    f.write(content)

print("FILE UPDATED SUCCESSFULLY")

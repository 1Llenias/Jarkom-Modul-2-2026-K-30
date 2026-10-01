#!/bin/bash
cat > /var/www/html/admin <<'EOF'
<!DOCTYPE html>
<html>
<body>
    <h1>Secret Admin Area</h1>
    <p>Authenticated successfully.</p>
</body>
</html>
EOF

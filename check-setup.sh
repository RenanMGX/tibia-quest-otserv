#!/bin/bash
# OTServer Docker Pre-flight Check Script

echo "========================================"
echo "OTServer Docker Pre-flight Check"
echo "========================================"
echo ""

PASS=0
FAIL=0

# Color functions
pass() {
    echo "✓ $1"
    ((PASS++))
}

fail() {
    echo "✗ $1"
    ((FAIL++))
}

warn() {
    echo "⚠ $1"
}

# Check Docker
echo "Checking Docker..."
if command -v docker &> /dev/null; then
    DOCKER_VERSION=$(docker --version)
    pass "Docker installed: $DOCKER_VERSION"
else
    fail "Docker not installed or not in PATH"
fi

# Check Docker Compose
echo ""
echo "Checking Docker Compose..."
if command -v docker-compose &> /dev/null; then
    COMPOSE_VERSION=$(docker-compose --version)
    pass "Docker Compose installed: $COMPOSE_VERSION"
else
    fail "Docker Compose not installed or not in PATH"
fi

# Check Docker daemon
echo ""
echo "Checking Docker daemon..."
if docker info > /dev/null 2>&1; then
    pass "Docker daemon is running"
else
    fail "Docker daemon is not running. Start Docker Desktop/Service"
fi

# Check required files
echo ""
echo "Checking project files..."
if [ -f "docker-compose.yml" ]; then
    pass "docker-compose.yml exists"
else
    fail "docker-compose.yml not found"
fi

if [ -f ".env" ]; then
    pass ".env configuration exists"
else
    fail ".env file not found"
fi

if [ -d "sources" ]; then
    pass "sources directory exists"
else
    fail "sources directory not found"
fi

if [ -d "server" ]; then
    pass "server directory exists"
else
    fail "server directory not found"
fi

if [ -d "web_site" ]; then
    pass "web_site directory exists"
else
    fail "web_site directory not found"
fi

if [ -d "docker" ]; then
    pass "docker directory exists"
else
    fail "docker directory not found"
fi

# Check Dockerfiles
echo ""
echo "Checking Dockerfiles..."
if [ -f "docker/Dockerfile.game" ]; then
    pass "Dockerfile.game exists"
else
    fail "Dockerfile.game not found"
fi

if [ -f "docker/Dockerfile.web" ]; then
    pass "Dockerfile.web exists"
else
    fail "Dockerfile.web not found"
fi

# Check database files
echo ""
echo "Checking database files..."
if [ -f "server/database_otserv.sql" ]; then
    pass "database_otserv.sql exists"
else
    warn "database_otserv.sql not found (optional)"
fi

if [ -f "sources/schema.sql" ]; then
    pass "schema.sql exists"
else
    warn "schema.sql not found (optional)"
fi

# Check disk space
echo ""
echo "Checking system resources..."
AVAILABLE_SPACE=$(df . | awk 'NR==2 {print $4}')
if [ "$AVAILABLE_SPACE" -gt 10485760 ]; then  # 10GB in KB
    pass "Sufficient disk space available ($(df -h . | awk 'NR==2 {print $4}'))"
else
    warn "Limited disk space available ($(df -h . | awk 'NR==2 {print $4}')). Recommended 10GB+"
fi

# Check Docker resources
echo ""
echo "Checking Docker configuration..."
docker_memory=$(docker info --format='{{.MemTotal}}')
if [ ! -z "$docker_memory" ] && [ "$docker_memory" -gt 4294967296 ]; then  # 4GB in bytes
    pass "Docker has sufficient memory ($(numfmt --to=iec $docker_memory 2>/dev/null || echo $docker_memory))"
else
    warn "Docker memory might be limited ($(numfmt --to=iec $docker_memory 2>/dev/null || echo $docker_memory)). Recommended 8GB+"
fi

# Check configuration validity
echo ""
echo "Validating configurations..."
if docker-compose config > /dev/null 2>&1; then
    pass "docker-compose.yml is valid"
else
    fail "docker-compose.yml has syntax errors"
fi

if [ -f ".env" ]; then
    # Check if environment variables are set
    if grep -q "MYSQL_HOST" .env; then
        pass ".env has required MySQL variables"
    else
        fail ".env missing MYSQL_HOST variable"
    fi
else
    fail ".env file not found"
fi

# Network check
echo ""
echo "Checking network..."
if docker network ls | grep -q "otserver-net"; then
    warn "Network 'otserver-net' already exists (will be reused)"
else
    pass "Network 'otserver-net' will be created"
fi

# Port availability
echo ""
echo "Checking port availability..."
PORTS_TO_CHECK="7171 7172 7173 80 443 3306"
for port in $PORTS_TO_CHECK; do
    if ! netstat -tuln 2>/dev/null | grep -q ":$port " && ! ss -tuln 2>/dev/null | grep -q ":$port "; then
        pass "Port $port is available"
    else
        warn "Port $port might be in use (check .env to change)"
    fi
done

# Summary
echo ""
echo "========================================"
echo "Pre-flight Check Summary"
echo "========================================"
echo "✓ Passed: $PASS"
echo "✗ Failed: $FAIL"
echo ""

if [ $FAIL -eq 0 ]; then
    echo "✓ All checks passed! Ready to run:"
    echo "  make build    # Build images"
    echo "  make up       # Start services"
    echo "  make status   # Check status"
    exit 0
else
    echo "✗ Some checks failed. Please fix the issues above."
    exit 1
fi

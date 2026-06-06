#!/usr/bin/env bash
set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║   Production Intelligence Platform - Setup Script         ║${NC}"
echo -e "${BLUE}╚════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Detect OS
OS="unknown"
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    OS="linux"
elif [[ "$OSTYPE" == "darwin"* ]]; then
    OS="macos"
elif [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "cygwin" ]] || [[ "$OSTYPE" == "win32" ]]; then
    OS="windows"
fi

echo -e "${BLUE}Detected OS: ${GREEN}$OS${NC}"
echo ""

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to check version
check_version() {
    local cmd=$1
    local min_version=$2
    local current_version=$($cmd --version 2>&1 | grep -oE '[0-9]+\.[0-9]+' | head -1)
    
    if [ -z "$current_version" ]; then
        return 1
    fi
    
    # Simple version comparison
    if [ "$(printf '%s\n' "$min_version" "$current_version" | sort -V | head -n1)" = "$min_version" ]; then
        return 0
    else
        return 1
    fi
}

# Check prerequisites
echo -e "${YELLOW}Checking prerequisites...${NC}"
echo ""

MISSING_DEPS=()

# Check Docker
if command_exists docker; then
    echo -e "${GREEN}✓${NC} Docker installed: $(docker --version)"
else
    echo -e "${RED}✗${NC} Docker not found"
    MISSING_DEPS+=("docker")
fi

# Check Docker Compose
if command_exists docker-compose || docker compose version >/dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} Docker Compose installed"
else
    echo -e "${RED}✗${NC} Docker Compose not found"
    MISSING_DEPS+=("docker-compose")
fi

# Check Java (optional for development)
if command_exists java; then
    JAVA_VERSION=$(java -version 2>&1 | grep -oE 'version "[0-9]+' | grep -oE '[0-9]+')
    if [ "$JAVA_VERSION" -ge 17 ]; then
        echo -e "${GREEN}✓${NC} Java $JAVA_VERSION installed"
    else
        echo -e "${YELLOW}⚠${NC} Java $JAVA_VERSION found (Java 17+ recommended)"
    fi
else
    echo -e "${YELLOW}⚠${NC} Java not found (optional for development)"
fi

# Check Maven (optional for development)
if command_exists mvn; then
    echo -e "${GREEN}✓${NC} Maven installed: $(mvn --version | head -1)"
else
    echo -e "${YELLOW}⚠${NC} Maven not found (optional for development)"
fi

# Check Node.js (optional for development)
if command_exists node; then
    NODE_VERSION=$(node --version | grep -oE '[0-9]+' | head -1)
    if [ "$NODE_VERSION" -ge 18 ]; then
        echo -e "${GREEN}✓${NC} Node.js $(node --version) installed"
    else
        echo -e "${YELLOW}⚠${NC} Node.js $(node --version) found (v18+ recommended)"
    fi
else
    echo -e "${YELLOW}⚠${NC} Node.js not found (optional for development)"
fi

echo ""

# Exit if critical dependencies missing
if [ ${#MISSING_DEPS[@]} -ne 0 ]; then
    echo -e "${RED}Missing critical dependencies: ${MISSING_DEPS[*]}${NC}"
    echo ""
    echo "Please install the missing dependencies:"
    echo ""
    if [[ "$OS" == "macos" ]]; then
        echo "  brew install docker docker-compose"
    elif [[ "$OS" == "linux" ]]; then
        echo "  # Follow instructions at https://docs.docker.com/engine/install/"
    elif [[ "$OS" == "windows" ]]; then
        echo "  # Install Docker Desktop from https://www.docker.com/products/docker-desktop"
    fi
    echo ""
    exit 1
fi

# Create .env file if it doesn't exist
if [ ! -f .env ]; then
    echo -e "${YELLOW}Creating .env file from template...${NC}"
    cp .env.example .env
    
    # Generate random JWT secret
    if command_exists openssl; then
        JWT_SECRET=$(openssl rand -base64 32)
        if [[ "$OS" == "macos" ]]; then
            sed -i '' "s|JWT_SECRET=.*|JWT_SECRET=$JWT_SECRET|" .env
        else
            sed -i "s|JWT_SECRET=.*|JWT_SECRET=$JWT_SECRET|" .env
        fi
        echo -e "${GREEN}✓${NC} Generated secure JWT secret"
    else
        echo -e "${YELLOW}⚠${NC} Please manually set JWT_SECRET in .env file (32+ characters)"
    fi
    
    echo -e "${GREEN}✓${NC} Created .env file"
    echo ""
else
    echo -e "${GREEN}✓${NC} .env file already exists"
    echo ""
fi

# Validate .env file
echo -e "${YELLOW}Validating configuration...${NC}"
source .env

VALIDATION_ERRORS=()

if [ ${#JWT_SECRET} -lt 32 ]; then
    VALIDATION_ERRORS+=("JWT_SECRET must be at least 32 characters")
fi

if [ -z "$DB_PASSWORD" ] || [ "$DB_PASSWORD" == "change_me_in_production" ]; then
    echo -e "${YELLOW}⚠${NC} Using default DB_PASSWORD (change for production)"
fi

if [ ${#VALIDATION_ERRORS[@]} -ne 0 ]; then
    echo -e "${RED}Configuration errors:${NC}"
    for error in "${VALIDATION_ERRORS[@]}"; do
        echo -e "  ${RED}✗${NC} $error"
    done
    echo ""
    exit 1
fi

echo -e "${GREEN}✓${NC} Configuration valid"
echo ""

# Ask user what to do
echo -e "${BLUE}What would you like to do?${NC}"
echo "  1) Start with Docker Compose (recommended for quick start)"
echo "  2) Build Docker images only"
echo "  3) Setup development environment"
echo "  4) Run tests"
echo "  5) Exit"
echo ""
read -p "Enter choice [1-5]: " choice

case $choice in
    1)
        echo ""
        echo -e "${YELLOW}Starting application with Docker Compose...${NC}"
        echo ""
        
        # Check if containers are already running
        if docker-compose ps | grep -q "Up"; then
            echo -e "${YELLOW}Containers already running. Stopping first...${NC}"
            docker-compose down
        fi
        
        # Start services
        docker-compose up -d
        
        echo ""
        echo -e "${GREEN}✓${NC} Application started successfully!"
        echo ""
        echo -e "${BLUE}Access the application:${NC}"
        echo -e "  Frontend:  ${GREEN}http://localhost${NC}"
        echo -e "  Backend:   ${GREEN}http://localhost:8080${NC}"
        echo -e "  API Docs:  ${GREEN}http://localhost:8080/actuator${NC}"
        echo ""
        echo -e "${BLUE}Default credentials:${NC}"
        echo -e "  Username: ${GREEN}admin${NC}"
        echo -e "  Password: ${GREEN}Admin@123${NC}"
        echo ""
        echo -e "${YELLOW}View logs:${NC} docker-compose logs -f"
        echo -e "${YELLOW}Stop:${NC}      docker-compose down"
        echo ""
        ;;
        
    2)
        echo ""
        echo -e "${YELLOW}Building Docker images...${NC}"
        echo ""
        docker-compose build
        echo ""
        echo -e "${GREEN}✓${NC} Images built successfully!"
        echo ""
        ;;
        
    3)
        echo ""
        echo -e "${YELLOW}Setting up development environment...${NC}"
        echo ""
        
        # Start only MySQL
        docker-compose up -d mysql
        echo -e "${GREEN}✓${NC} MySQL started"
        
        # Wait for MySQL to be ready
        echo -e "${YELLOW}Waiting for MySQL to be ready...${NC}"
        sleep 10
        
        # Setup backend
        if command_exists mvn; then
            echo ""
            echo -e "${YELLOW}Installing backend dependencies...${NC}"
            cd backend
            mvn clean install -DskipTests
            cd ..
            echo -e "${GREEN}✓${NC} Backend dependencies installed"
        fi
        
        # Setup frontend
        if command_exists npm; then
            echo ""
            echo -e "${YELLOW}Installing frontend dependencies...${NC}"
            cd frontend
            npm install
            cd ..
            echo -e "${GREEN}✓${NC} Frontend dependencies installed"
        fi
        
        echo ""
        echo -e "${GREEN}✓${NC} Development environment ready!"
        echo ""
        echo -e "${BLUE}To start development:${NC}"
        echo -e "  Backend:  ${YELLOW}cd backend && mvn spring-boot:run${NC}"
        echo -e "  Frontend: ${YELLOW}cd frontend && npm run dev${NC}"
        echo ""
        ;;
        
    4)
        echo ""
        echo -e "${YELLOW}Running tests...${NC}"
        echo ""
        
        if command_exists mvn; then
            cd backend
            mvn test
            cd ..
        else
            echo -e "${RED}Maven not found. Cannot run tests.${NC}"
            exit 1
        fi
        ;;
        
    5)
        echo "Exiting..."
        exit 0
        ;;
        
    *)
        echo -e "${RED}Invalid choice${NC}"
        exit 1
        ;;
esac

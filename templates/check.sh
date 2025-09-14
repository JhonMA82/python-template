#!/bin/bash
set -e

echo "🔍 Verificando estándares Python modernos..."

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

run_check() {
    local check_name="$1"
    local command="$2"
    
    echo -e "${YELLOW}$check_name...${NC}"
    if eval "$command"; then
        echo -e "${GREEN}✅ $check_name pasó${NC}"
    else
        echo -e "${RED}❌ $check_name falló${NC}"
        exit 1
    fi
    echo ""
}

# Verificar que estamos en un proyecto Python
if [[ ! -f "pyproject.toml" ]]; then
    echo -e "${RED}❌ No se encontró pyproject.toml. ¿Estás en un proyecto Python?${NC}"
    exit 1
fi

# Ejecutar checks
run_check "📋 Ruff linting" "uv run ruff check ."
run_check "🎨 Ruff formatting" "uv run ruff format --check ."
run_check "🔍 MyPy type checking" "uv run mypy src/"
run_check "🧪 Tests con cobertura" "uv run pytest --cov=src --cov-fail-under=80"
run_check "🛡️ Security scan" "uv run bandit -r src/ -f json"

echo -e "${GREEN}✅ Todos los checks pasaron correctamente!${NC}"
echo ""
echo "🚀 El proyecto está listo para commit/deploy"
echo "👉 Recuerda ejecutar 'uv run pre-commit install' para activar los hooks de pre-commit."
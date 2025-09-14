#!/bin/bash
# Script para crear proyecto Python con estándares modernos
# Uso: curl -sSL https://raw.githubusercontent.com/USERNAME/python-template/main/setup_python.sh | bash -s PROJECT_NAME

set -e

PROJECT_NAME=${1:-"mi-proyecto"}
GITHUB_USER=${2:-"tu-usuario"}
REPO_NAME=${3:-"python-template"}
REPO_URL="https://raw.githubusercontent.com/$GITHUB_USER/$REPO_NAME/main"

echo "🚀 Creando proyecto Python moderno: $PROJECT_NAME"

# Verificar que uv está instalado
if ! command -v uv &> /dev/null; then
    echo "❌ uv no está instalado. Instalando..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    export PATH="$HOME/.cargo/bin:$PATH"
fi

# Crear proyecto con uv
echo "📦 Creando estructura base con uv..."
uv init --package "$PROJECT_NAME"
cd "$PROJECT_NAME"

echo "⬇️ Descargando archivos de configuración..."

# Función para descargar con manejo de errores
download_file() {
    local url="$1"
    local output="$2"
    local description="$3"
    
    if curl -sSL "$url" -o "$output" 2>/dev/null; then
        echo "✅ $description descargado"
    else
        echo "⚠️ No se pudo descargar $description, usando configuración básica"
        return 1
    fi
}

# Descargar archivos de configuración
download_file "$REPO_URL/templates/.claude.md" ".claude.md" "Claude rules"
download_file "$REPO_URL/templates/.pre-commit-config.yaml" ".pre-commit-config.yaml" "Pre-commit config"

# Descargar y agregar configuración a pyproject.toml
if curl -sSL "$REPO_URL/templates/pyproject.toml.append" >> pyproject.toml 2>/dev/null; then
    echo "✅ Configuración pyproject.toml agregada"
else
    echo "⚠️ Usando configuración pyproject.toml básica"
    cat >> pyproject.toml << 'EOF'

[tool.ruff]
line-length = 88
target-version = "py38"
src = ["src"]

[tool.ruff.lint]
select = ["E", "W", "F", "I", "N", "UP", "S", "B", "C4"]
ignore = ["E501", "S101"]

[tool.mypy]
python_version = "3.8"
disallow_untyped_defs = true
warn_return_any = true

[tool.pytest.ini_options]
testpaths = ["tests"]
addopts = ["--cov=src", "--cov-fail-under=80"]
EOF
fi

# Crear main.py
MAIN_PATH="src/$(echo "$PROJECT_NAME" | tr '-' '_')/main.py"
if download_file "$REPO_URL/templates/main.py.template" "$MAIN_PATH" "Main template"; then
    sed -i.bak "s/PROJECT_NAME_PLACEHOLDER/$(echo "$PROJECT_NAME" | tr '-' '_')/g" "$MAIN_PATH" && rm -f "$MAIN_PATH.bak"
else
    cat > "$MAIN_PATH" << 'EOF'
"""Main module following Python modern standards."""

from __future__ import annotations

import asyncio
from typing import Any


async def main() -> dict[str, Any]:
    """Main application entry point.
    
    Returns:
        Dictionary with application status
    """
    return {"status": "success", "message": "Application running"}


if __name__ == "__main__":
    result = asyncio.run(main())
    print(result)
EOF
fi

# Crear test
if download_file "$REPO_URL/templates/test_main.py.template" "tests/test_main.py" "Test template"; then
    sed -i.bak "s/PROJECT_NAME_PLACEHOLDER/$(echo "$PROJECT_NAME" | tr '-' '_')/g" tests/test_main.py && rm -f tests/test_main.py.bak
else
    cat > tests/test_main.py << EOF
"""Tests for main module."""

import pytest

from $(echo "$PROJECT_NAME" | tr '-' '_').main import main


@pytest.mark.asyncio
async def test_main():
    """Test main function returns expected structure."""
    result = await main()
    
    assert isinstance(result, dict)
    assert "status" in result
    assert result["status"] == "success"
EOF
fi

# Crear py.typed
touch "src/$(echo "$PROJECT_NAME" | tr '-' '_')/py.typed"

# Crear script de verificación
mkdir -p scripts
if download_file "$REPO_URL/templates/check.sh" "scripts/check.sh" "Check script"; then
    chmod +x scripts/check.sh
else
    cat > scripts/check.sh << 'EOF'
#!/bin/bash
set -e

echo "🔍 Verificando estándares Python..."

echo "📋 Ruff linting..."
uv run ruff check .

echo "🎨 Ruff formatting..."
uv run ruff format --check .

echo "🔍 MyPy type checking..."
uv run mypy src/

echo "🧪 Tests con cobertura..."
uv run pytest --cov=src --cov-fail-under=80

echo "✅ Todos los checks pasaron!"
EOF
    chmod +x scripts/check.sh
fi

echo "📦 Instalando dependencias de desarrollo..."
uv add --dev ruff mypy pytest pytest-cov pytest-asyncio pre-commit bandit

echo "🔧 Configurando pre-commit hooks..."
uv run pre-commit install 2>/dev/null || echo "⚠️ Pre-commit hooks no configurados (requiere archivos de template)"

echo ""
echo "✅ Proyecto $PROJECT_NAME creado exitosamente!"
echo ""
echo "📋 Próximos pasos:"
echo "1. cd $PROJECT_NAME"
echo "2. code . (abrir en VS Code con Claude)"
echo ""
echo "🔧 Comandos disponibles:"
echo "uv run python -m $(echo "$PROJECT_NAME" | tr '-' '_').main"
echo "uv run pytest"
echo "./scripts/check.sh"
echo ""
echo "📖 Para usar con Claude Code, revisar .claude.md"

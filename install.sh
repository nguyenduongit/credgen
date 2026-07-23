#!/bin/sh
set -e

REPO="https://github.com/nguyenduongit/credgen.git"
INSTALL_DIR="${CREDGEN_INSTALL_DIR:-$HOME/.local/bin}"
TMP_DIR="$(mktemp -d)"

cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT

echo "==> Kiểm tra Rust/Cargo..."
if ! command -v cargo >/dev/null 2>&1; then
  echo "Lỗi: cần có 'cargo' (Rust) để build. Cài Rust tại: https://www.rust-lang.org/tools/install"
  exit 1
fi

echo "==> Tải mã nguồn credgen..."
if command -v git >/dev/null 2>&1; then
  git clone --depth 1 "$REPO" "$TMP_DIR/credgen" >/dev/null 2>&1
else
  echo "Lỗi: cần có 'git' để tải mã nguồn."
  exit 1
fi

echo "==> Build (release)..."
cd "$TMP_DIR/credgen"
cargo build --release --quiet

mkdir -p "$INSTALL_DIR"
cp target/release/credgen "$INSTALL_DIR/credgen"
chmod +x "$INSTALL_DIR/credgen"

echo ""
echo "✅ Đã cài credgen vào: $INSTALL_DIR/credgen"

case ":$PATH:" in
  *":$INSTALL_DIR:"*)
    echo "Chạy ngay bằng lệnh: credgen"
    ;;
  *)
    echo "⚠️  $INSTALL_DIR chưa có trong PATH."
    echo "   Thêm dòng sau vào ~/.bashrc hoặc ~/.zshrc rồi mở terminal mới:"
    echo "   export PATH=\"$INSTALL_DIR:\$PATH\""
    echo ""
    echo "   Hoặc chạy trực tiếp: $INSTALL_DIR/credgen"
    ;;
esac

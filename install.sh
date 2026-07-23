#!/bin/sh
set -e

REPO_OWNER="nguyenduongit"
REPO_NAME="credgen"
INSTALL_DIR="${CREDGEN_INSTALL_DIR:-$HOME/.local/bin}"

detect_asset() {
  os="$(uname -s)"
  arch="$(uname -m)"
  case "$os" in
    Linux)
      echo "credgen-linux-x86_64" ;;
    Darwin)
      case "$arch" in
        arm64) echo "credgen-macos-arm64" ;;
        *)     echo "credgen-macos-x86_64" ;;
      esac
      ;;
    *)
      echo "" ;;
  esac
}

install_from_release() {
  asset="$1"
  latest_url="https://github.com/${REPO_OWNER}/${REPO_NAME}/releases/latest/download/${asset}"
  echo "==> Đang tải bản build sẵn: $asset"
  mkdir -p "$INSTALL_DIR"
  if curl -fsSL "$latest_url" -o "$INSTALL_DIR/credgen" 2>/dev/null; then
    chmod +x "$INSTALL_DIR/credgen"
    return 0
  fi
  return 1
}

install_from_source() {
  echo "==> Không có bản build sẵn phù hợp, build từ mã nguồn..."
  if ! command -v cargo >/dev/null 2>&1; then
    echo "Lỗi: cần 'cargo' (Rust) để build từ mã nguồn. Cài tại: https://www.rust-lang.org/tools/install"
    exit 1
  fi
  if ! command -v git >/dev/null 2>&1; then
    echo "Lỗi: cần 'git' để tải mã nguồn."
    exit 1
  fi
  tmp_dir="$(mktemp -d)"
  trap 'rm -rf "$tmp_dir"' EXIT
  git clone --depth 1 "https://github.com/${REPO_OWNER}/${REPO_NAME}.git" "$tmp_dir/credgen" >/dev/null 2>&1
  cd "$tmp_dir/credgen"
  cargo build --release --quiet
  mkdir -p "$INSTALL_DIR"
  cp target/release/credgen "$INSTALL_DIR/credgen"
  chmod +x "$INSTALL_DIR/credgen"
}

asset="$(detect_asset)"
if [ -n "$asset" ] && install_from_release "$asset"; then
  echo "✅ Đã cài (bản build sẵn) vào: $INSTALL_DIR/credgen"
else
  install_from_source
  echo "✅ Đã cài (build từ mã nguồn) vào: $INSTALL_DIR/credgen"
fi

case ":$PATH:" in
  *":$INSTALL_DIR:"*) : ;;
  *)
    echo "(Đã cài vào $INSTALL_DIR — nếu muốn gõ 'credgen' từ lần sau,"
    echo " thêm dòng này vào ~/.zshrc hoặc ~/.bashrc: export PATH=\"$INSTALL_DIR:\$PATH\")"
    ;;
esac

echo ""
echo "==> Chạy chương trình ngay bây giờ..."
echo ""
exec "$INSTALL_DIR/credgen" < /dev/tty

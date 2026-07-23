# credgen

CLI sinh username/password **xác định (deterministic)** từ tên tài khoản + secret key, dùng Argon2id để băm. Không lưu trữ bất kỳ dữ liệu nào — cùng tên + cùng secret key luôn cho ra đúng lại username/password đó.

- Username: 16 ký tự (chữ thường + số)
- Password: 16 ký tự (đảm bảo có chữ hoa, chữ thường, số, ký tự đặc biệt)
- Tên tài khoản có dấu tiếng Việt sẽ tự động được chuẩn hoá (bỏ dấu, viết thường)

## Cài đặt nhanh

**Linux / macOS:**
```bash
curl -fsSL https://raw.githubusercontent.com/nguyenduongit/credgen/main/install.sh | sh
```

**Windows (PowerShell):**
```powershell
iwr https://raw.githubusercontent.com/nguyenduongit/credgen/main/install.ps1 -useb | iex
```

Script tự tải bản build sẵn (binary) tương ứng OS từ [GitHub Releases](https://github.com/nguyenduongit/credgen/releases) — không cần cài Rust hay build gì cả.

## Chạy thủ công từ mã nguồn

```bash
git clone https://github.com/nguyenduongit/credgen.git
cd credgen
cargo build --release
./target/release/credgen
```

## Lưu ý bảo mật

- Secret key **không được lưu ở đâu cả** — hãy tự nhớ. Mất secret key nghĩa là không thể tái tạo lại username/password.
- Không chia sẻ secret key cho bất kỳ ai.

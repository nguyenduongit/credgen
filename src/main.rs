use argon2::{Algorithm, Argon2, Params, Version};
use deunicode::deunicode;
use std::io::{self, IsTerminal, Write};

/// Đọc secret key: ẩn ký tự nếu chạy trong terminal thật, đọc thường nếu bị pipe (vd: script/test)
fn read_secret() -> String {
    if io::stdin().is_terminal() {
        rpassword::prompt_password("Nhập secret key (ẩn khi gõ, tự nhớ, không lưu ở đâu khác): ")
            .expect("không đọc được secret key")
    } else {
        prompt("Nhập secret key: ")
    }
}

// Pepper cố định của ứng dụng (không bí mật, chỉ để tách domain băm với ứng dụng khác)
const PEPPER: &str = "credgen-v1-app-pepper";

/// Chuẩn hoá tên tài khoản: bỏ dấu tiếng Việt, viết thường, chỉ giữ chữ+số
fn normalize_name(name: &str) -> String {
    deunicode(name)
        .to_lowercase()
        .chars()
        .filter(|c| c.is_ascii_alphanumeric())
        .collect()
}

/// Băm (secret, salt) bằng Argon2id -> ra out_len byte xác định
fn derive_bytes(secret: &str, salt: &str, out_len: usize) -> Vec<u8> {
    // Tham số theo khuyến nghị OWASP cho Argon2id: m=19MiB, t=2, p=1
    let params = Params::new(19456, 2, 1, Some(out_len))
        .expect("tham số Argon2 không hợp lệ");
    let argon2 = Argon2::new(Algorithm::Argon2id, Version::V0x13, params);

    let mut out = vec![0u8; out_len];
    argon2
        .hash_password_into(secret.as_bytes(), salt.as_bytes(), &mut out)
        .expect("băm thất bại");
    out
}

/// Sinh username 16 ký tự: chữ thường + số
fn gen_username(bytes: &[u8]) -> String {
    const CHARSET: &[u8] = b"abcdefghijklmnopqrstuvwxyz0123456789";
    (0..16)
        .map(|i| CHARSET[bytes[i] as usize % CHARSET.len()] as char)
        .collect()
}

/// Sinh password 16 ký tự: đảm bảo có đủ chữ hoa, chữ thường, số, ký tự đặc biệt
fn gen_password(bytes: &[u8]) -> String {
    const LOWER: &[u8] = b"abcdefghijklmnopqrstuvwxyz";
    const UPPER: &[u8] = b"ABCDEFGHIJKLMNOPQRSTUVWXYZ";
    const DIGIT: &[u8] = b"0123456789";
    const SPECIAL: &[u8] = b"!@#$%^&*()-_=+?";
    let categories: [&[u8]; 4] = [LOWER, UPPER, DIGIT, SPECIAL];

    // Bước 1: đảm bảo mỗi vị trí i lấy luân phiên từ 1 trong 4 nhóm ký tự
    // => đảm bảo password luôn có đủ cả 4 loại ký tự
    let mut chars: Vec<char> = (0..16)
        .map(|i| {
            let cat = categories[i % 4];
            let idx = bytes[i] as usize % cat.len();
            cat[idx] as char
        })
        .collect();

    // Bước 2: xáo trộn vị trí (Fisher-Yates) dựa trên byte băm, vẫn xác định (deterministic)
    for i in (1..chars.len()).rev() {
        let j = bytes[16 + (chars.len() - i)] as usize % (i + 1);
        chars.swap(i, j);
    }

    chars.into_iter().collect()
}

fn prompt(label: &str) -> String {
    print!("{label}");
    io::stdout().flush().ok();
    let mut s = String::new();
    io::stdin().read_line(&mut s).expect("không đọc được input");
    s.trim().to_string()
}

fn main() {
    println!("=== Trình sinh Username/Password (Argon2id, xác định, không lưu trữ) ===\n");

    let name = prompt("Nhập tên tài khoản (vd: Nguyen Van Nam): ");
    if name.is_empty() {
        eprintln!("Lỗi: tên tài khoản không được để trống.");
        std::process::exit(1);
    }

    let secret = read_secret();
    if secret.is_empty() {
        eprintln!("Lỗi: secret key không được để trống.");
        std::process::exit(1);
    }

    let norm_name = normalize_name(&name);
    if norm_name.is_empty() {
        eprintln!("Lỗi: tên tài khoản sau khi chuẩn hoá bị rỗng, hãy nhập tên khác.");
        std::process::exit(1);
    }

    let salt = format!("{norm_name}:{PEPPER}");
    // 16 byte cho username + 16 byte chọn ký tự password + 16 byte để xáo trộn = 48 byte
    let derived = derive_bytes(&secret, &salt, 48);

    let username = gen_username(&derived[0..16]);
    let password = gen_password(&derived[16..48]);

    println!("\n--- Kết quả (giống hệt mỗi lần với cùng tên + secret key) ---");
    println!("Username: {username}");
    println!("Password: {password}");
    println!("\nLưu ý: Công cụ KHÔNG lưu trữ bất kỳ dữ liệu nào. Hãy tự nhớ secret key,");
    println!("vì mất secret key đồng nghĩa không thể tái tạo lại username/password này.");
}

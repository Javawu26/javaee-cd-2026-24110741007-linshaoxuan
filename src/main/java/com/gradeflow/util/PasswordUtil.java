package com.gradeflow.util;

import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.security.spec.InvalidKeySpecException;
import java.util.Base64;

/**
 * 使用 PBKDF2-HMAC-SHA256 保存账号密码，避免在内存和数据库中保存明文。
 * 密码散列与盐值随账号写入 MySQL，重启后仍使用同一组凭据。
 */
public final class PasswordUtil {
    private static final String ALGORITHM = "PBKDF2WithHmacSHA256";
    private static final int ITERATIONS = 50_000;
    private static final int KEY_LENGTH = 256;
    private static final int SALT_BYTES = 16;
    private static final SecureRandom RANDOM = new SecureRandom();

    private PasswordUtil() {
    }

    public static HashedPassword hash(String rawPassword) {
        byte[] salt = new byte[SALT_BYTES];
        RANDOM.nextBytes(salt);
        byte[] derived = derive(rawPassword, salt);
        return new HashedPassword(
                Base64.getEncoder().encodeToString(derived),
                Base64.getEncoder().encodeToString(salt)
        );
    }

    public static boolean verify(String rawPassword, String expectedHash, String saltBase64) {
        if (rawPassword == null || expectedHash == null || saltBase64 == null) {
            return false;
        }
        try {
            byte[] salt = Base64.getDecoder().decode(saltBase64);
            byte[] actual = derive(rawPassword, salt);
            byte[] expected = Base64.getDecoder().decode(expectedHash);
            return MessageDigest.isEqual(expected, actual);
        } catch (IllegalArgumentException ex) {
            return false;
        }
    }

    private static byte[] derive(String rawPassword, byte[] salt) {
        PBEKeySpec spec = new PBEKeySpec(rawPassword.toCharArray(), salt, ITERATIONS, KEY_LENGTH);
        try {
            SecretKeyFactory factory = SecretKeyFactory.getInstance(ALGORITHM);
            return factory.generateSecret(spec).getEncoded();
        } catch (NoSuchAlgorithmException | InvalidKeySpecException ex) {
            throw new IllegalStateException("当前 JDK 不支持安全的密码散列算法", ex);
        } finally {
            spec.clearPassword();
        }
    }

    public static final class HashedPassword {
        private final String hash;
        private final String salt;

        public HashedPassword(String hash, String salt) {
            this.hash = hash;
            this.salt = salt;
        }

        public String hash() {
            return hash;
        }

        public String salt() {
            return salt;
        }
    }
}

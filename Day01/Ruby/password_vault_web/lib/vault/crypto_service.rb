require 'openssl'
require 'base64'
require 'digest'

module Vault
  # Single Responsibility Principle: Handles only encryption and decryption
  class CryptoService
    SALT = 'password_vault_salt_v2'.freeze
    ITERATIONS = 20_000
    KEY_LENGTH = 32

    def initialize(master_password)
      @key = derive_key(master_password)
    end

    def encrypt(plaintext)
      cipher = OpenSSL::Cipher.new('aes-256-cbc')
      cipher.encrypt
      cipher.key = @key
      iv = cipher.random_iv

      encrypted = cipher.update(plaintext) + cipher.final
      "#{Base64.strict_encode64(iv)}:#{Base64.strict_encode64(encrypted)}"
    end

    def decrypt(data)
      iv_b64, ct_b64 = data.split(':')
      iv = Base64.strict_decode64(iv_b64)
      ciphertext = Base64.strict_decode64(ct_b64)

      decipher = OpenSSL::Cipher.new('aes-256-cbc')
      decipher.decrypt
      decipher.key = @key
      decipher.iv = iv

      decipher.update(ciphertext) + decipher.final
    end

    private

    def derive_key(password)
      OpenSSL::PKCS5.pbkdf2_hmac_sha1(password, SALT, ITERATIONS, KEY_LENGTH)
    end
  end
end

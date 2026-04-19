require 'sqlite3'
require 'openssl'
require 'base64'
require 'digest'
require 'io/console'

# ==============================================================================
# Domain/Core Logic
# ==============================================================================

module CryptoUtils
  SALT = 'password_vault_salt'.freeze

  def self.derive_key(password)
    OpenSSL::PKCS5.pbkdf2_hmac_sha1(password, SALT, 20_000, 32)
  end

  def self.hash_password(password)
    Digest::SHA256.hexdigest("vault_salt_#{password}")
  end

  def self.encrypt(plaintext, key)
    cipher = OpenSSL::Cipher.new('aes-256-cbc')
    cipher.encrypt
    cipher.key = key
    iv = cipher.random_iv

    encrypted = cipher.update(plaintext) + cipher.final
    "#{Base64.strict_encode64(iv)}:#{Base64.strict_encode64(encrypted)}"
  end

  def self.decrypt(data, key)
    iv_b64, ct_b64 = data.split(':')
    iv         = Base64.strict_decode64(iv_b64)
    ciphertext = Base64.strict_decode64(ct_b64)

    decipher = OpenSSL::Cipher.new('aes-256-cbc')
    decipher.decrypt
    decipher.key = key
    decipher.iv  = iv

    decipher.update(ciphertext) + decipher.final
  end
end

class Database
  DB_FILE = 'vault.db'.freeze

  def initialize
    @db = SQLite3::Database.new(DB_FILE)
    setup_database
  end

  def connection
    @db
  end

  private

  def setup_database
    @db.execute <<-SQL
      CREATE TABLE IF NOT EXISTS master (
        id   INTEGER PRIMARY KEY CHECK (id = 1),
        hash TEXT NOT NULL
      );
    SQL

    @db.execute <<-SQL
      CREATE TABLE IF NOT EXISTS entries (
        id       INTEGER PRIMARY KEY AUTOINCREMENT,
        service  TEXT NOT NULL UNIQUE,
        username TEXT NOT NULL,
        password TEXT NOT NULL
      );
    SQL
  end
end

class MasterKeyRepository
  def initialize(db_connection)
    @db = db_connection
  end

  def save_hash(hash)
    @db.execute('INSERT OR REPLACE INTO master (id, hash) VALUES (1, ?)', [hash])
  end

  def get_hash
    row = @db.get_first_row('SELECT hash FROM master WHERE id = 1')
    row ? row[0] : nil
  end

  def set?
    !get_hash.nil?
  end
end

class EntryRepository
  def initialize(db_connection)
    @db = db_connection
  end

  def create(service, username, encrypted_password)
    @db.execute(
      'INSERT INTO entries (service, username, password) VALUES (?, ?, ?)',
      [service, username, encrypted_password]
    )
    true
  rescue SQLite3::ConstraintException
    false
  end

  def get_by_service(service)
    row = @db.get_first_row(
      'SELECT username, password FROM entries WHERE service = ?', [service]
    )
    return nil if row.nil?
    { username: row[0], password: row[1] }
  end

  def list_services
    rows = @db.execute('SELECT service FROM entries ORDER BY service')
    rows.map { |r| r[0] }
  end

  def delete(service)
    @db.execute('DELETE FROM entries WHERE service = ?', [service])
    @db.changes > 0
  end
end

class VaultService
  def initialize(master_password, master_repo, entry_repo)
    @master_password = master_password
    @master_repo = master_repo
    @entry_repo = entry_repo
    @key = CryptoUtils.derive_key(master_password)
  end

  def setup_or_verify_master!
    if @master_repo.set?
      return verify_master
    else
      save_master_hash
      return :first_run
    end
  end

  def add_entry(service, username, password)
    encrypted = CryptoUtils.encrypt(password, @key)
    @entry_repo.create(service, username, encrypted)
  end

  def list_services
    @entry_repo.list_services
  end

  def get_entry(service)
    record = @entry_repo.get_by_service(service)
    return nil unless record

    record[:password] = CryptoUtils.decrypt(record[:password], @key)
    record
  end

  def delete_entry(service)
    @entry_repo.delete(service)
  end

  private

  def save_master_hash
    hash = CryptoUtils.hash_password(@master_password)
    @master_repo.save_hash(hash)
  end

  def verify_master
    stored_hash = @master_repo.get_hash
    if stored_hash == CryptoUtils.hash_password(@master_password)
      :verified
    else
      :denied
    end
  end
end

# ==============================================================================
# Presentation Layer (CLI)
# ==============================================================================

class CLI
  def initialize
    @vault_service = nil
  end

  def start
    print_welcome
    authenticate
    main_loop
  end

  private

  def print_welcome
    puts '╔══════════════════════════════════╗'
    puts '║       🔐  PASSWORD VAULT  🔐     ║'
    puts '╚══════════════════════════════════╝'
    puts
  end

  def authenticate
    master = prompt_secret('Enter master password: ')
    
    if master.empty?
      puts '❌  Master password cannot be empty.'
      exit 1
    end

    db = Database.new
    master_repo = MasterKeyRepository.new(db.connection)
    entry_repo = EntryRepository.new(db.connection)
    
    @vault_service = VaultService.new(master, master_repo, entry_repo)
    status = @vault_service.setup_or_verify_master!

    case status
    when :first_run
      puts '🆕  First run — master password saved. Welcome!'
    when :verified
      puts '✅  Master password verified. Welcome back!'
    when :denied
      puts '❌  Wrong master password. Access denied.'
      exit 1
    end
    puts
  end

  def main_loop
    loop do
      print_menu
      choice = prompt('Choose an option: ')
      handle_choice(choice)
      puts
    end
  end

  def print_menu
    puts '=== Password Vault ==='
    puts '1. Add entry'
    puts '2. List services'
    puts '3. Get entry'
    puts '4. Delete entry'
    puts '5. Exit'
    puts
  end

  def handle_choice(choice)
    case choice
    when '1' then add_entry
    when '2' then list_services
    when '3' then get_entry
    when '4' then delete_entry
    when '5'
      puts '👋  Goodbye! Stay safe.'
      exit 0
    else
      puts '⚠️  Invalid option. Please choose 1-5.'
    end
  end

  def add_entry
    print_separator
    service  = prompt('Service name: ')
    username = prompt('Username: ')
    password = prompt_secret('Password: ')

    if service.empty? || username.empty? || password.empty?
      puts '⚠️  All fields are required.'
    elsif @vault_service.add_entry(service, username, password)
      puts "✅  Entry for '#{service}' saved."
    else
      puts "⚠️  An entry for '#{service}' already exists."
    end
  end

  def list_services
    print_separator
    services = @vault_service.list_services
    if services.empty?
      puts '📭  No entries stored yet.'
    else
      puts "📋  Stored services (#{services.length}):"
      services.each_with_index { |s, i| puts "   #{i + 1}. #{s}" }
    end
  end

  def get_entry
    print_separator
    service = prompt('Service name: ')
    entry   = @vault_service.get_entry(service)
    if entry
      puts "🔑  #{service}"
      puts "   Username: #{entry[:username]}"
      puts "   Password: #{entry[:password]}"
    else
      puts "❌  No entry found for '#{service}'."
    end
  end

  def delete_entry
    print_separator
    service = prompt('Service name to delete: ')
    confirm = prompt("Are you sure you want to delete '#{service}'? (y/n): ")
    if confirm.downcase == 'y'
      if @vault_service.delete_entry(service)
        puts "🗑️  Entry for '#{service}' deleted."
      else
        puts "❌  No entry found for '#{service}'."
      end
    else
      puts '↩️  Deletion cancelled.'
    end
  end

  def prompt(message)
    print message
    gets.chomp
  end

  def prompt_secret(message)
    print message
    password = $stdin.noecho(&:gets).chomp
    puts
    password
  end

  def print_separator
    puts '-' * 40
  end
end

if $PROGRAM_NAME == __FILE__
  CLI.new.start
end

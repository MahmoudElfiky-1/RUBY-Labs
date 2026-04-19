require 'digest'

module Vault
  # Single Responsibility Principle: Handles only master password verification
  class MasterKey
    SALT = 'master_hash_v2'.freeze

    def initialize(db_connection)
      @db = db_connection
    end

    def setup?( )
      row = @db.get_first_row('SELECT hash FROM master WHERE id = 1')
      !row.nil?
    end

    def save!(password)
      hash = hash_password(password)
      @db.execute('INSERT OR REPLACE INTO master (id, hash) VALUES (1, ?)', [hash])
    end

    def verify?(password)
      row = @db.get_first_row('SELECT hash FROM master WHERE id = 1')
      return false if row.nil?
      
      row['hash'] == hash_password(password)
    end

    private

    def hash_password(password)
      Digest::SHA256.hexdigest("#{SALT}_#{password}")
    end
  end
end

module Vault
  # Repository Pattern: Encapsulates the logic to access data source for entries.
  # Dependency Inversion: Relies on abstractions (db connection and crypto service) passed in.
  class EntryRepository
    def initialize(db_connection, crypto_service)
      @db = db_connection
      @crypto = crypto_service
    end

    def all
      @db.execute('SELECT * FROM entries ORDER BY service')
    end

    def find_by_service(service)
      row = @db.get_first_row('SELECT * FROM entries WHERE service = ?', [service])
      return nil unless row
      
      {
        id: row['id'],
        service: row['service'],
        username: row['username'],
        password: @crypto.decrypt(row['password'])
      }
    end

    def create(service, username, password)
      encrypted_password = @crypto.encrypt(password)
      begin
        @db.execute(
          'INSERT INTO entries (service, username, password) VALUES (?, ?, ?)',
          [service, username, encrypted_password]
        )
        true
      rescue SQLite3::ConstraintException
        false
      end
    end

    def delete(id)
      @db.execute('DELETE FROM entries WHERE id = ?', [id])
      @db.changes > 0
    end
  end
end

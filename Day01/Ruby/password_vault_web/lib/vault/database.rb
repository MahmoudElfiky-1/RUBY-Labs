require 'sqlite3'
require 'singleton'

module Vault
  # Implements the Singleton pattern to ensure only one DB instance is created.
  class Database
    include Singleton

    DB_FILE = 'vault.db'.freeze

    attr_reader :connection

    def initialize
      @connection = SQLite3::Database.new(DB_FILE)
      @connection.results_as_hash = true
      setup_tables
    end

    private

    def setup_tables
      @connection.execute <<-SQL
        CREATE TABLE IF NOT EXISTS master (
          id INTEGER PRIMARY KEY CHECK (id = 1),
          hash TEXT NOT NULL
        );
      SQL

      @connection.execute <<-SQL
        CREATE TABLE IF NOT EXISTS entries (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          service TEXT NOT NULL UNIQUE,
          username TEXT NOT NULL,
          password TEXT NOT NULL
        );
      SQL
    end
  end
end

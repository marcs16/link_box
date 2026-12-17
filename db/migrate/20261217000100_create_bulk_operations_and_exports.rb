# frozen_string_literal: true

class CreateBulkOperationsAndExports < ActiveRecord::Migration[8.1]
  def change
    create_table :bulk_operations do |t|
      t.string :idempotency_key, null: false
      t.string :operation_type, null: false
      t.string :status, null: false, default: 'pending'
      t.jsonb :request_payload, null: false, default: {}
      t.jsonb :result_payload, null: false, default: {}

      t.timestamps
    end

    add_index :bulk_operations, :idempotency_key, unique: true
    add_index :bulk_operations, :status

    create_table :exports do |t|
      t.string :format, null: false
      t.string :status, null: false, default: 'pending'
      t.jsonb :filters, null: false, default: {}
      t.text :content
      t.text :error_message

      t.timestamps
    end

    add_index :exports, :status
    add_index :exports, :created_at
  end
end

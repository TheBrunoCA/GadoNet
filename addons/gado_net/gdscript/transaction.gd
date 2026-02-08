## Represents an active database transaction.
class_name GadoNetTransaction
extends RefCounted

var _client: GadoNetClient
var _transaction_id: String
var _is_active: bool = true


## Initializes the transaction.
func _init(client: GadoNetClient, transaction_id: String) -> void:
	_client = client
	_transaction_id = transaction_id


## Returns true if the transaction is still active.
func is_active() -> bool:
	return _is_active and _client.has_transaction(_transaction_id)


## Commits the transaction.
func commit() -> void:
	if not _is_active: return
	_client.commit_transaction(_transaction_id)
	_is_active = false


## Commits the transaction asynchronously.
func commit_async() -> void:
	if not _is_active: return
	await _client.commit_transaction_async(_transaction_id)
	_is_active = false


## Rolls back the transaction.
func rollback() -> void:
	if not _is_active: return
	_client.rollback_transaction(_transaction_id)
	_is_active = false


## Rolls back the transaction asynchronously.
func rollback_async() -> void:
	if not _is_active: return
	await _client.rollback_transaction_async(_transaction_id)
	_is_active = false


## Executes a non-query SQL statement within this transaction.
func execute(sql: String, parameters: Dictionary = {}) -> int:
	_check_active()
	return _client.execute(sql, parameters, _transaction_id)


## Executes a non-query SQL statement asynchronously within this transaction.
func execute_async(sql: String, parameters: Dictionary = {}) -> int:
	_check_active()
	return await _client.execute_async(sql, parameters, _transaction_id)


## Executes a query within this transaction and returns the results.
func query(sql: String, parameters: Dictionary = {}) -> Array:
	_check_active()
	return _client.query(sql, parameters, _transaction_id)


## Executes a query asynchronously within this transaction.
func query_async(sql: String, parameters: Dictionary = {}) -> Array:
	_check_active()
	return await _client.query_async(sql, parameters, _transaction_id)


## Executes a scalar query within this transaction.
func scalar(sql: String, parameters: Dictionary = {}) -> Variant:
	_check_active()
	return _client.scalar(sql, parameters, _transaction_id)


## Executes a scalar query asynchronously within this transaction.
func scalar_async(sql: String, parameters: Dictionary = {}) -> Variant:
	_check_active()
	return await _client.scalar_async(sql, parameters, _transaction_id)


## Ensures rollback is called if the transaction object is destroyed while still active.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		if _is_active:
			rollback()


func _check_active() -> void:
	if not _is_active:
		push_error("GadoNet: Transaction is no longer active.")

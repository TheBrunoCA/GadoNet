## Abstract base class for database clients.
@abstract
class_name GadoNetClient
extends Node

var _provider_name: String
var _connection_string: String


## Initializes the client with provider name and connection string.
func _init(provider_name: String, connection_string: String) -> void:
	_register_factory()
	_provider_name = provider_name
	_connection_string = connection_string


@abstract func _get_csharp_factory_scripts() -> CSharpScript


## Returns true if the transaction exists.
func has_transaction(tx: String) -> bool:
	return GadoNet.has_transaction(tx)


## Starts a new transaction and returns a Transaction object.
func begin_transaction(isolation_level: int = 0) -> GadoNetTransaction:
	var tx_id = GadoNet.begin_transaction(_provider_name, _connection_string, isolation_level)
	return GadoNetTransaction.new(self, tx_id)


## Starts a new transaction asynchronously and returns a Transaction object.
func begin_transaction_async(isolation_level: int = 0) -> GadoNetTransaction:
	var tx_id = await GadoNet.begin_transaction_async(_provider_name, _connection_string, isolation_level)
	return GadoNetTransaction.new(self, tx_id)


## Commits the transaction. Internal use only.
func commit_transaction(transaction_id: String) -> void:
	GadoNet.commit_transaction(transaction_id)


## Commits the transaction asynchronously. Internal use only.
func commit_transaction_async(transaction_id: String) -> void:
	await GadoNet.commit_transaction_async(transaction_id)


## Rolls back the transaction. Internal use only.
func rollback_transaction(transaction_id: String) -> void:
	GadoNet.rollback_transaction(transaction_id)


## Rolls back the transaction asynchronously. Internal use only.
func rollback_transaction_async(transaction_id: String) -> void:
	await GadoNet.rollback_transaction_async(transaction_id)


## Executes a non-query SQL statement.
func execute(sql: String, parameters: Dictionary = {} , tx_id: String = "") -> int:
	return GadoNet.execute(_provider_name, _connection_string, sql, parameters, tx_id)


## Executes a non-query SQL statement asynchronously.
func execute_async(sql: String, parameters: Dictionary = {} , tx_id: String = "") -> int:
	return await GadoNet.execute_async(_provider_name, _connection_string, sql, parameters, tx_id)


## Executes a query and returns the results.
func query(sql: String, parameters: Dictionary = {} , tx_id: String = "") -> Array:
	return GadoNet.query(_provider_name, _connection_string, sql, parameters, tx_id)


## Executes a query asynchronously.
func query_async(sql: String, parameters: Dictionary = {} , tx_id: String = "") -> Array:
	return await GadoNet.query_async(_provider_name, _connection_string, sql, parameters, tx_id)


## Executes a scalar query.
func scalar(sql: String, parameters: Dictionary = {} , tx_id: String = "") -> Variant:
	return GadoNet.scalar(_provider_name, _connection_string, sql, parameters, tx_id)


## Executes a scalar query asynchronously.
func scalar_async(sql: String, parameters: Dictionary = {} , tx_id: String = "") -> Variant:
	return await GadoNet.scalar_async(_provider_name, _connection_string, sql, parameters, tx_id)


func _register_factory() -> bool:
	var factory := _get_csharp_factory_scripts().new()
	return GadoNetBridge.RegisterProvider(factory)

## GDScript wrapper for GadoNetBridge.
extends Node


## Returns true if the transaction exists.
## [param tx]: Transaction ID.
func has_transaction(tx: String) -> bool:
	return GadoNetBridge.HasTransaction(tx)


## Starts a new transaction and returns its ID.
## [param provider_name]: ADO.NET provider.
## [param connection_string]: Connection string.
## [param isolation_level]: Isolation level (0 for default).
func begin_transaction(provider_name: String, connection_string: String, isolation_level: int = 0) -> String:
	return GadoNetBridge.BeginTransaction(provider_name, connection_string, isolation_level)


## Starts a new transaction asynchronously.
## [param provider_name]: ADO.NET provider.
## [param connection_string]: Connection string.
## [param isolation_level]: Isolation level (0 for default).
func begin_transaction_async(provider_name: String, connection_string: String, isolation_level: int = 0) -> String:
	return await Job.new(begin_transaction.bind(provider_name, connection_string, isolation_level)).run()


## Commits the transaction.
## [param transaction_id]: Transaction ID.
func commit_transaction(transaction_id: String) -> void:
	GadoNetBridge.CommitTransaction(transaction_id)


## Commits the transaction asynchronously.
## [param transaction_id]: Transaction ID.
func commit_transaction_async(transaction_id: String) -> void:
	await Job.new(commit_transaction.bind(transaction_id)).run()


## Rolls back the transaction.
## [param transaction_id]: Transaction ID.
func rollback_transaction(transaction_id: String) -> void:
	GadoNetBridge.RollbackTransaction(transaction_id)


## Rolls back the transaction asynchronously.
## [param transaction_id]: Transaction ID.
func rollback_transaction_async(transaction_id: String) -> void:
	await Job.new(rollback_transaction.bind(transaction_id)).run()


## Executes a non-query SQL statement.
## [param provider_name]: ADO.NET provider.
## [param connection_string]: Connection string.
## [param sql]: SQL command.
## [param parameters]: Command parameters.
## [param tx_id]: Optional transaction ID.
func execute(provider_name: String, connection_string: String, sql: String, parameters: Dictionary = {} , tx_id: String = "") -> int:
	return GadoNetBridge.Execute(provider_name, connection_string, sql, parameters, tx_id)


## Executes a non-query SQL statement asynchronously.
## [param provider_name]: ADO.NET provider.
## [param connection_string]: Connection string.
## [param sql]: SQL command.
## [param parameters]: Command parameters.
## [param tx_id]: Optional transaction ID.
func execute_async(provider_name: String, connection_string: String, sql: String, parameters: Dictionary = {} , tx_id: String = "") -> int:
	return await Job.new(execute.bind(provider_name, connection_string, sql, parameters, tx_id)).run()


## Executes a query and returns the results.
## [param provider_name]: ADO.NET provider.
## [param connection_string]: Connection string.
## [param sql]: SQL query.
## [param parameters]: Query parameters.
## [param tx_id]: Optional transaction ID.
func query(provider_name: String, connection_string: String, sql: String, parameters: Dictionary = {} , tx_id: String = "") -> Array:
	return GadoNetBridge.Query(provider_name, connection_string, sql, parameters, tx_id)


## Executes a query asynchronously.
## [param provider_name]: ADO.NET provider.
## [param connection_string]: Connection string.
## [param sql]: SQL query.
## [param parameters]: Query parameters.
## [param tx_id]: Optional transaction ID.
func query_async(provider_name: String, connection_string: String, sql: String, parameters: Dictionary = {} , tx_id: String = "") -> Array:
	return await Job.new(query.bind(provider_name, connection_string, sql, parameters, tx_id)).run()


## Executes a scalar query.
## [param provider_name]: ADO.NET provider.
## [param connection_string]: Connection string.
## [param sql]: SQL query.
## [param parameters]: Query parameters.
## [param tx_id]: Optional transaction ID.
func scalar(provider_name: String, connection_string: String, sql: String, parameters: Dictionary = {} , tx_id: String = "") -> Variant:
	return GadoNetBridge.Scalar(provider_name, connection_string, sql, parameters, tx_id)


## Executes a scalar query asynchronously.
## [param provider_name]: ADO.NET provider.
## [param connection_string]: Connection string.
## [param sql]: SQL query.
## [param parameters]: Query parameters.
## [param tx_id]: Optional transaction ID.
func scalar_async(provider_name: String, connection_string: String, sql: String, parameters: Dictionary = {} , tx_id: String = "") -> Variant:
	return await Job.new(scalar.bind(provider_name, connection_string, sql, parameters, tx_id)).run()


## Helper class for executing callables in the WorkerThreadPool.
class Job:
	var callable: Callable
	signal done(results)


	func _init(p_callable: Callable) -> void:
		callable = p_callable


	func run(p_high_priority: bool = false, description: String = "") -> Variant:
		var task := func(): done.emit(callable.call())
		var id := WorkerThreadPool.add_task(task, p_high_priority, description)
		var results = await done
		WorkerThreadPool.wait_for_task_completion(id)
		return results

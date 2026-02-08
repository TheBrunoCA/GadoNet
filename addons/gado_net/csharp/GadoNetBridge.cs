using Godot;
using Godot.Collections;
using System;
using System.Data;
using System.Data.Common;

public partial class GadoNetBridge : Node
{
	private readonly System.Collections.Generic.Dictionary<string, DbTransaction> _activeTransactions = [];

	/// <summary>Checks if a transaction exists.</summary>
	/// <param name="tx">Transaction ID.</param>
	public bool HasTransaction(string tx)
	{
		if (string.IsNullOrEmpty(tx)) return false;
		return _activeTransactions.ContainsKey(tx);
	}

	public bool RegisterProvider(GadoNetFactoryScript factoryScript)
	{
		string providerName = "";
		DbProviderFactory factoryInstance;
		try
		{
			providerName = factoryScript.GetProviderInvariantName();
			factoryInstance = factoryScript.GetFactoryInstance();
			DbProviderFactories.RegisterFactory(providerName, factoryInstance);
			return true;
		}
		catch (Exception e)
		{
			GD.Print($"Failed to Register {providerName} as a factory. Error: {e.Message}");
			return false;
		}
	}

	/// <summary>Starts a new transaction.</summary>
	/// <param name="providerName">ADO.NET provider.</param>
	/// <param name="connectionString">Connection string.</param>
	/// <param name="isolationLevel">Isolation level (0 for default).</param>
	public string BeginTransaction(string providerName, string connectionString, int isolationLevel)
	{
		try
		{
			var connection = CreateConnection(providerName, connectionString);
			connection.Open();
			var transaction = isolationLevel == 0 ? connection.BeginTransaction() : connection.BeginTransaction((IsolationLevel)isolationLevel);
			string id = Guid.NewGuid().ToString();
			_activeTransactions[id] = transaction;
			return id;
		}
		catch (Exception e)
		{
			GD.PushError($"Error on BeginTransaction: {e.Message}");
			return string.Empty;
		}
	}
	private void FinalizeTransaction(string id, bool commit)
	{
		if (!_activeTransactions.Remove(id, out var tx)) return;
		using (tx)
		using (tx.Connection)
		{
			if (commit)
			{
				tx.Commit();
				return;
			}
			tx.Rollback();
		}
	}

	/// <summary>Commits a transaction.</summary>
	/// <param name="transactionId">Transaction ID.</param>
	public void CommitTransaction(string transactionId)
	{
		try
		{
			FinalizeTransaction(transactionId, true);
		}
		catch (Exception e)
		{
			GD.PushError($"Error on CommitTransaction: {e.Message}");
		}
	}

	/// <summary>Rolls back a transaction.</summary>
	/// <param name="transactionId">Transaction ID.</param>
	public void RollbackTransaction(string transactionId)
	{
		try
		{
			FinalizeTransaction(transactionId, false);
		}
		catch (Exception e)
		{
			GD.PushError($"Error on RollbackTransaction: {e.Message}");
		}
	}


	/// <summary>Executes a non-query SQL command.</summary>
	/// <param name="providerName">ADO.NET provider.</param>
	/// <param name="connectionString">Connection string.</param>
	/// <param name="sql">SQL command.</param>
	/// <param name="parameters">Command parameters.</param>
	/// <param name="txId">Optional transaction ID.</param>
	public int Execute(string providerName, string connectionString, string sql, Dictionary<string, Variant> parameters, string txId)
	{
		var transaction = GetTransaction(txId);
		var connection = transaction?.Connection;
		var isNewConnection = connection is null;

		if (isNewConnection)
		{
			connection = CreateConnection(providerName, connectionString);
			connection.Open();
		}

		try
		{
			using var command = connection.CreateCommand();
			command.CommandText = sql;
			command.Transaction = transaction;
			AddParameters(command, parameters);
			return command.ExecuteNonQuery();
		}
		catch (Exception e)
		{
			GD.PushError($"Error on Execute: {e.Message}");
			return -1;
		}
		finally { if (isNewConnection) connection.Dispose(); }
	}

	/// <summary>Executes a query and returns results.</summary>
	/// <param name="providerName">ADO.NET provider.</param>
	/// <param name="connectionString">Connection string.</param>
	/// <param name="sql">SQL query.</param>
	/// <param name="parameters">Query parameters.</param>
	/// <param name="txId">Optional transaction ID.</param>
	public Array<Dictionary<string, Variant>> Query(string providerName, string connectionString, string sql, Dictionary<string, Variant> parameters, string txId)
	{
		var transaction = GetTransaction(txId);
		var connection = transaction?.Connection;
		var isNewConnection = connection is null;

		if (isNewConnection)
		{
			connection = CreateConnection(providerName, connectionString);
			connection.Open();
		}

		try
		{
			using var command = connection.CreateCommand();
			command.CommandText = sql;
			command.Transaction = transaction;
			AddParameters(command, parameters);
			using var reader = command.ExecuteReader();
			return ReadResults(reader);
		}
		catch (Exception e)
		{
			GD.PushError($"Error on Query: {e.Message}");
			return null;
		}
		finally { if (isNewConnection) connection.Dispose(); }
	}

	/// <summary>Executes a scalar query.</summary>
	/// <param name="providerName">ADO.NET provider.</param>
	/// <param name="connectionString">Connection string.</param>
	/// <param name="sql">SQL query.</param>
	/// <param name="parameters">Query parameters.</param>
	/// <param name="txId">Optional transaction ID.</param>
	public Variant Scalar(string providerName, string connectionString, string sql, Dictionary<string, Variant> parameters, string txId)
	{
		var transaction = GetTransaction(txId);
		var connection = transaction?.Connection;
		var isNewConnection = connection is null;

		if (isNewConnection)
		{
			connection = CreateConnection(providerName, connectionString);
			connection.Open();
		}

		try
		{
			using var command = connection.CreateCommand();
			command.CommandText = sql;
			command.Transaction = transaction;
			AddParameters(command, parameters);
			return ConvertToVariant(command.ExecuteScalar());
		}
		catch (Exception e)
		{
			GD.PushError($"Error on Scalar: {e.Message}");
			return new Variant();
		}
		finally { if (isNewConnection) connection.Dispose(); }
	}

	private DbConnection CreateConnection(string providerName, string connectionString)
	{
		var factory = DbProviderFactories.GetFactory(providerName);
		var connection = factory.CreateConnection() ?? throw new Exception($"Failed to create connection for provider {providerName} | {connectionString}");
		connection.ConnectionString = connectionString;
		return connection;
	}
	private DbTransaction GetTransaction(string tx)
	{
		if (string.IsNullOrEmpty(tx)) return null;
		if (!_activeTransactions.TryGetValue(tx, out var transaction)) throw new Exception($"Transaction {tx} not found");
		return transaction;
	}
	private void AddParameters(DbCommand command, Dictionary<string, Variant> parameters)
	{
		if (parameters is null || parameters.Count == 0) return;
		foreach (var key in parameters.Keys)
		{
			var parameter = command.CreateParameter();
			parameter.ParameterName = key.ToString();
			parameter.Value = ConvertFromVariant(parameters[key]) ?? DBNull.Value;
			command.Parameters.Add(parameter);
		}
	}
	private object ConvertFromVariant(Variant v)
	{
		return v.VariantType switch
		{
			Variant.Type.Nil => DBNull.Value,
			Variant.Type.Bool => v.AsBool(),
			Variant.Type.Int => v.AsInt64(),
			Variant.Type.Float => v.AsDouble(),
			Variant.Type.String => v.AsString(),
			Variant.Type.PackedByteArray => v.AsByteArray(),
			_ => v.Obj
		};
	}
	private Array<Dictionary<string, Variant>> ReadResults(DbDataReader reader)
	{
		Array<Dictionary<string, Variant>> results = [];

		while (reader.Read())
		{
			Dictionary<string, Variant> row = [];

			for (int i = 0; i < reader.FieldCount; i++)
			{
				string columnName = reader.GetName(i);
				object value = reader.GetValue(i);
				row[columnName] = ConvertToVariant(value);
			}

			results.Add(row);
		}
		return results;
	}
	private Variant ConvertToVariant(object value) => value switch
	{
		DBNull _ => new Variant(),

		string v => Variant.From(v),
		char v => Variant.From(v.ToString()),

		long v => Variant.From(v),
		int v => Variant.From(v),
		short v => Variant.From(v),
		sbyte v => Variant.From(v),

		ulong v => (v <= long.MaxValue) ? Variant.From((long)v) : Variant.From(v.ToString()),
		uint v => Variant.From((long)v),
		ushort v => Variant.From(v),
		byte v => Variant.From(v),

		double v => Variant.From(v),
		float v => Variant.From(v),
		decimal v => Variant.From((double)v),

		bool v => Variant.From(v),
		Guid v => Variant.From(v.ToString()),
		DateTime v => Variant.From(v.ToString("o")),
		DateTimeOffset v => Variant.From(v.ToString("o")),
		TimeSpan v => Variant.From(v.TotalSeconds),

		byte[] v => Variant.From(v),
		int[] v => Variant.From(v),
		long[] v => Variant.From(v),
		float[] v => Variant.From(v),
		double[] v => Variant.From(v),
		string[] v => Variant.From(v),
		char[] v => Variant.From(new string(v)),

		_ => value.ToString()
	};
}

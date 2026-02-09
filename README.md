# GadoNet

A robust ADO.NET bridge for Godot 4.x.

GadoNet provides a high-performance, asynchronous bridge between Godot's GDScript and the standard ADO.NET ecosystem. It allows Godot developers to utilize industry-standard database providers through a unified, GDScript-friendly API while maintaining the power and safety of C# data access layers.

## Requirements

- **Godot 4.x (.NET/Mono Edition)**.
- **C# Solution**: A valid `.csproj` must exist in the project root.
- **Build**: The project must be built (using the MSBuild hammer icon) at least once.

## Installation

1. Copy the `gado_net` directory into your project's `res://addons/` folder or install it via asset library.
2. Ensure you have created a C# solution via **Project > Tools > C# > Create C# Solution**.
3. Build the project.
4. Enable the **GadoNet** plugin in **Project Settings > Plugins**.

**Note on initial installation**: You may see errors in the output console regarding missing singletons (`GadoNet` or `GadoNetBridge`). Once the plugin is active and the C# code is compiled, these errors should not appear again.

## Core Concepts

GadoNet operates through two main Autoloads:
- `GadoNetBridge`: The internal C# bridge handling ADO.NET `DbProviderFactories`.
- `GadoNet`: A GDScript wrapper providing a clean API and asynchronous execution via `WorkerThreadPool`.

## Usage

While GadoNet can be used directly via the singletons, it is designed to be used through provider-specific clients (like `GadoSQLite`).

### Direct Querying

```gdscript
# All operations support named parameters using Dictionaries
var parameters = {"@id": 123}
var results = GadoNet.query(provider_name, connection_string, "SELECT * FROM users WHERE id = @id", parameters)
```

### Asynchronous Operations

GadoNet leverages `WorkerThreadPool` to prevent main-thread stalling during database I/O.

```gdscript
func load_data_async():
    var results = await GadoNet.query_async(provider, conn_str, "SELECT * FROM large_table")
    process_results(results)
```

### Transactions

Transactions ensure atomicity and are managed through the `GadoNetTransaction` class.

```gdscript
var tx_id = GadoNet.begin_transaction(provider, conn_str)
GadoNet.execute(provider, conn_str, "UPDATE accounts SET balance = balance - 100", {}, tx_id)
GadoNet.commit_transaction(tx_id)
```

## Creating a Provider

To implement a new database provider (e.g., PostgreSQL, MySQL):

1. **C# Factory**: Inherit from `GadoNetFactoryScript` and return the specific `DbProviderFactory`.
2. **GDScript Client**: Inherit from `GadoNetClient` and implement `_get_csharp_factory_script()`.
3. **Plugin Wrapper**: Inherit from `GadoNetProviderPlugin` instead of `EditorPlugin` to automate NuGet package installation.

## Technical Specifications

- **Type Mapping**: Automatic conversion between ADO.NET types and Godot `Variant`.
- **Async Model**: Non-blocking calls using `await` and internal `Job` management.
- **Transaction Safety**: Automatic rollback on object destruction if not committed.

## License

See LICENCE.md

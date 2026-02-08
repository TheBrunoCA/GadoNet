using Godot;
using System.Data.Common;

public abstract partial class GadoNetFactoryScript : RefCounted
{
    public abstract DbProviderFactory GetFactoryInstance();
    public abstract string GetProviderInvariantName();
}

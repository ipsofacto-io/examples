package ipso.examples.approved_modules

approved_registry_prefix := "registry.terraform.io/ipsofacto-io/"

safe_local_module(src) if {
	startswith(src, "./modules/")
	not contains(src, "\\")
	rest := trim_prefix(src, "./modules/")
	rest != ""
	segments := split(rest, "/")
	every seg in segments {
		seg != ""
		seg != "."
		seg != ".."
	}
}

approved_source(src) if {
	startswith(src, approved_registry_prefix)
	not contains(src, "..")
	not contains(src, "\\")
	rest := trim_prefix(src, approved_registry_prefix)
	rest != ""
}

approved_source(src) if {
	safe_local_module(src)
}

deny contains {"msg": msg, "address": addr} if {
	walk(object.get(input, "configuration", {}), [path, val])
	count(path) > 0
	path[count(path) - 1] == "module_calls"
	is_object(val)
	some name, call in val
	is_object(call)
	src := object.get(call, "source", "")
	not approved_source(src)
	addr := sprintf("module.%s", [name])
	msg := sprintf("%s uses unapproved module source %q", [addr, src])
}

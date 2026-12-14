package ipso.examples.approved_modules

approved_prefixes := [
	"registry.terraform.io/ipsofacto-io/",
	"./modules/",
]

approved_source(src) if {
	some prefix in approved_prefixes
	startswith(src, prefix)
}

deny contains {"msg": msg, "address": addr} if {
	some name, call in object.get(object.get(object.get(input, "configuration", {}), "root_module", {}), "module_calls", {})
	src := object.get(call, "source", "")
	not approved_source(src)
	addr := sprintf("module.%s", [name])
	msg := sprintf("%s uses unapproved module source %q", [addr, src])
}

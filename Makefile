.PHONY: help macbookair macbookair-update macbookair-remove flakeupdate fmt check

.DEFAULT_GOAL := help

help:
	>&2 echo 'You must specify an environment' && exit 1

macbookair:
	nix run . -- switch --flake '.#ruaidhridevery@macbookair' -b backup

macbookair-update: | flakeupdate macbookair

macbookair-remove:
	nix run . -- uninstall --flake '.#ruaidhridevery@macbookair'
	echo 'Home manager uninstalled, I recommend restarting your session'

flakeupdate:
	nix flake update

fmt:
	nix fmt

check:
	nix flake check


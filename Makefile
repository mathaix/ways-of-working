.PHONY: test
test:
	node --test test/flow.test.mjs
	bash test/install.test.sh
	bash test/commands.test.sh

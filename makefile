all: dependencies

DART ?= dart

dependencies:
	$(DART) pub get

tests:
	$(DART) test

tests-to-json-file:
	-$(DART) test --reporter json > test-report.json

analyze:
	$(DART) analyze

analyze-hints:
	$(DART) analyze --fatal-infos

analyze-all: analyze-hints

.PHONY: all dependencies tests tests-to-json-file analyze analyze-hints analyze-all

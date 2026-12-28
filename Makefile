# blood-gemini — shared Blood 0.0.25 SDK for Google Gemini REST APIs
export PATH := $(HOME)/.blood/bin:$(HOME)/.local/bin:$(PATH)

.PHONY: check lint test pipeline

pipeline: check lint test

check:
	blood check --all-errors --format=compact

lint:
	blood lint

test:
	blood test --guard

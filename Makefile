CC ?= cc
CXX ?= c++

.PHONY: all lint test clean

all: build/encrypt build/program19 build/reversestring build/StackTest.class

build:
	mkdir -p $@

build/encrypt: encrypt.c | build
	$(CC) $(CPPFLAGS) $(CFLAGS) -std=c11 -Wall -Wextra -Wpedantic -Werror $< $(LDFLAGS) -o $@

build/program19: program19.cpp schedule.cpp schedule.h | build
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) -std=c++17 -Wall -Wextra -Wpedantic -Werror program19.cpp schedule.cpp $(LDFLAGS) -o $@

build/reversestring: reversestring.cpp | build
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) -std=c++17 -Wall -Wextra -Wpedantic -Werror $< $(LDFLAGS) -o $@

build/StackTest.class: Stack.java ArrayStack.java LinkedStack.java tests/StackTest.java | build
	javac -Xlint:all -Werror -d build $^

lint: all
	python3 -m py_compile links.py zeromean.py tests/test_samples.py
	php -l class_lib.php
	php -l sefunctions.php
	php -l tests/search_test.php

test: lint
	python3 -m unittest discover -s tests -v
	java -cp build StackTest
	php tests/search_test.php

clean:
	rm -rf build

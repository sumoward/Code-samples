#include <iostream>
#include <queue>
#include <stack>
#include <string>

int main() {
    std::string line;
    if (!std::getline(std::cin, line)) {
        std::cerr << "Expected one line of text\n";
        return 1;
    }

    std::queue<char> queue;
    std::stack<char> stack;
    for (char character : line) {
        queue.push(character);
    }
    while (!queue.empty()) {
        stack.push(queue.front());
        queue.pop();
    }
    while (!stack.empty()) {
        std::cout << stack.top();
        stack.pop();
    }
    std::cout << '\n';
}

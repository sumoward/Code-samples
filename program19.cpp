#include "schedule.h"

#include <exception>
#include <fstream>
#include <iostream>

int main(int argc, char* argv[]) {
    if (argc != 2) {
        std::cerr << "Usage: " << argv[0] << " JOBS_FILE\n";
        return 1;
    }

    std::ifstream input(argv[1]);
    if (!input) {
        std::cerr << "Cannot open jobs file\n";
        return 1;
    }

    try {
        for (const auto& crew : scheduleJobs(input)) {
            std::cout << "Crew " << crew.level << '\n';
            for (const auto& [job, start] : crew.assignments) {
                std::cout << "[Start= " << start << ", End= " << start + job.duration
                          << ", Level= " << job.level << ", Id= " << job.aircraft << "]\n";
            }
        }
    } catch (const std::exception& error) {
        std::cerr << error.what() << '\n';
        return 1;
    }
}

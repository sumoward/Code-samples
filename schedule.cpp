#include "schedule.h"

#include <istream>
#include <limits>
#include <sstream>
#include <stdexcept>
#include <string>

std::vector<Crew> scheduleJobs(std::istream& input) {
    std::vector<Crew> crews{{1, 0, {}}, {2, 0, {}}, {3, 0, {}}};
    std::string line;
    for (std::size_t lineNumber = 1; std::getline(input, line); ++lineNumber) {
        std::istringstream row(line);
        if (row >> std::ws && row.eof()) {
            continue;
        }

        Job job{};
        std::string extra;
        if (!(row >> job.aircraft >> job.level >> job.duration) || row >> extra ||
            job.aircraft <= 0 || job.level <= 0 || job.duration <= 0) {
            throw std::runtime_error("invalid job on line " + std::to_string(lineNumber));
        }

        Crew* selected = nullptr;
        for (auto& crew : crews) {
            if (crew.level >= job.level &&
                (selected == nullptr || crew.available < selected->available)) {
                selected = &crew;
            }
        }
        if (selected == nullptr) {
            throw std::runtime_error("no qualified crew for line " + std::to_string(lineNumber));
        }
        if (selected->available > std::numeric_limits<long long>::max() - job.duration) {
            throw std::runtime_error("schedule time exceeds supported range");
        }

        selected->assignments.push_back({job, selected->available});
        selected->available += job.duration;
    }
    if (!input.eof()) {
        throw std::runtime_error("could not finish reading jobs");
    }
    return crews;
}

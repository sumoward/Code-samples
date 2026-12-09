#ifndef SCHEDULE_H
#define SCHEDULE_H

#include <iosfwd>
#include <vector>

struct Job {
    int aircraft;
    int level;
    int duration;
};

struct Assignment {
    Job job;
    long long start;
};

struct Crew {
    int level;
    long long available = 0;
    std::vector<Assignment> assignments;
};

std::vector<Crew> scheduleJobs(std::istream& input);

#endif

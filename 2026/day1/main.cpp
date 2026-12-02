#include <algorithm>
#include <iostream>
#include <limits>
#include <string>
#include <unordered_map>
#include <vector>

#include "FileUtils.h"

using namespace std;

vector<int> FindMostCommonIds(const vector<vector<int>>& buckets,
                              const size_t& maxCount,
                              const size_t numMostCommonToFind)
{
    vector<int> result;
    result.reserve(numMostCommonToFind);

    for (size_t freq = maxCount;
         freq >= 1 && result.size() < numMostCommonToFind; --freq)
    {
        for (int num : buckets[freq])
        {
            result.push_back(num);
            if (result.size() == numMostCommonToFind)
            {
                break;
            }
        }
    }
    return result;
}

vector<int> FindLeastCommonIds(const vector<vector<int>>& buckets,
                               const size_t& minCount,
                               const size_t numLeastCommonToFind)
{
    vector<int> result;
    result.reserve(numLeastCommonToFind);

    for (size_t freq = minCount;
         freq < buckets.size() && result.size() < numLeastCommonToFind; ++freq)
    {
        for (int num : buckets[freq])
        {
            result.push_back(num);
            if (result.size() == numLeastCommonToFind)
            {
                break;
            }
        }
    }
    return result;
}

size_t MultiplyIds(const vector<int>& ids)
{
    size_t result = 1;
    for (const auto& id : ids)
    {
        result *= id;
    }
    return result;
}

int main(int argc, char* argv[])
{
    cout << "--- Day 1: Dusty Shed ---" << endl;

    if (argc < 2)
    {
        cerr << "Failed to provide input file path: ./aoc2026_day01 "
                "<input_file>.txt\n";
        return 1;
    }

    string inputFilePath = argv[1];

    // read file content
    vector<string> fileContent = ReadInputFile(inputFilePath);

    // calculate frequency of each id
    unordered_map<int, size_t> freqUMap = {};
    freqUMap.reserve(fileContent.size());

    for (const auto& strId : fileContent)
    {
        int id = stoi(strId);
        ++freqUMap[id];
    }

    // Find global max/min frequencies first
    size_t maxCount = 0;
    size_t minCount = numeric_limits<size_t>::max();
    for (const auto& [num, freq] : freqUMap)
    {
        maxCount = max(maxCount, freq);
        minCount = min(minCount, freq);
    }

    // Create buckets matching the count
    vector<vector<int>> buckets(maxCount + 1);
    for (const auto& [num, freq] : freqUMap)
    {
        buckets[freq].push_back(num);
    }

    // Part #1
    vector<int> mostCommonIds = FindMostCommonIds(buckets, maxCount, 3);
    size_t part1Result = MultiplyIds(mostCommonIds);
    cout << "Multiplying most common id's: " << part1Result << endl;

    // Part #2
    vector<int> leastCommonIds = FindLeastCommonIds(buckets, minCount, 3);
    size_t part2Result = MultiplyIds(leastCommonIds);
    cout << "Multiplying least common id's: " << part2Result << endl;

    return 0;
}
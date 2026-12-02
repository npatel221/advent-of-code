#include <algorithm>
#include <iostream>
#include <string>
#include <unordered_map>
#include <vector>

#include "FileUtils.h"

using namespace std;

vector<int> FindMostCommonIds(const vector<string>& idList,
                              const size_t numMostCommonToFind)
{
    int maxCount = 0;
    unordered_map<int, int> idToCountUMap = {};
    idToCountUMap.reserve(idList.size());

    for (const auto& strId : idList)
    {
        int id = stoi(strId);
        maxCount = max(maxCount, ++idToCountUMap[id]);
    }

    vector<vector<int>> buckets(maxCount + 1);
    for (const auto& [num, freq] : idToCountUMap)
    {
        buckets[freq].push_back(num);
    }

    vector<int> result;
    result.reserve(numMostCommonToFind);

    for (int freq = maxCount; freq >= 1 && result.size() < numMostCommonToFind;
         --freq)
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
    vector<int> mostCommonIds = FindMostCommonIds(fileContent, 3);
    size_t part1Result = MultiplyIds(mostCommonIds);
    cout << "Multiplying most common id's: " << part1Result << endl;
    return 0;
}

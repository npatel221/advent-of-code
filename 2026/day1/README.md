## Day 01: Dusty Shed
**Time complexity:** O(n)

**Space complexity:** O(n)

**Solution:**
```cpp
Multiplying most common id's: 11420235
Multiplying least common id's: 54025476
```

### Approach
- **Part 1:** Count ID frequencies with `std::unordered_map`, group IDs into frequency buckets, and scan from `maxCount` down to multiply the top 3.  
- **Part 2:** Scan the same frequency buckets from `minCount` up to multiply the bottom 3.

### Concepts
- Frequency counting
- Bucket sort
// What a C++ answer sees without any #include of its own. It is on the phone ready-made
// (all.pch). The big headers that few answers need are left out: compiler.js adds one of
// them (RARE) when the code names something from it.
#pragma once
#include <algorithm>
#include <any>
#include <array>
#include <bit>
#include <bitset>
#include <cassert>
#include <cctype>
#include <cerrno>
#include <cfloat>
#include <cinttypes>
#include <climits>
#include <cmath>
#include <compare>
#include <complex>
#include <concepts>
#include <cstdarg>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <ctime>
#include <deque>
#include <exception>
#include <forward_list>
#include <functional>
#include <initializer_list>
#include <iomanip>
#include <iostream>
#include <iterator>
#include <limits>
#include <list>
#include <map>
#include <memory>
#include <new>
#include <numbers>
#include <numeric>
#include <optional>
#include <queue>
#include <random>
#include <ranges>
#include <set>
#include <span>
#include <sstream>
#include <stack>
#include <stdexcept>
#include <string>
#include <string_view>
#include <tuple>
#include <type_traits>
#include <typeinfo>
#include <unordered_map>
#include <unordered_set>
#include <utility>
#include <variant>
#include <vector>
#include <unistd.h>
// GNU names that answers use now and then.
namespace std {
template <class T> constexpr T gnu_gcd(T a, T b) { return std::gcd(a, b); }
template <class T> constexpr int __lg(T n) { return 63 - __builtin_clzll((unsigned long long)n); }
}
#define __gcd gnu_gcd

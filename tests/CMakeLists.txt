file(GLOB_RECURSE TEST_SOURCES "*.cpp")

add_executable(unit_tests ${TEST_SOURCES})
target_link_libraries(unit_tests GTest::GTest GTest::Main)

include(GoogleTest)
gtest_discover_tests(unit_tests)
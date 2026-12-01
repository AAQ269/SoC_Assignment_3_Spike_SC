#include <systemc>
#include <iostream>
#include <fstream>
#include <cstdint>

using namespace sc_core;

extern int spike_main(int argc, char** argv);

extern void (*systemc_clock_hook)();
extern void (*systemc_cache_miss_hook)(uint64_t, bool);

static const sc_event* clock_event = nullptr;

static uint64_t step_count = 0;
static uint64_t miss_count = 0;
static uint64_t current_time_ns = 0;

static std::ofstream miss_log;

// SystemC clock synchronization
void synchronize_clock()
{
    wait(*clock_event);

    ++step_count;

    current_time_ns =
        sc_time_stamp().value() /
        sc_time(1, SC_NS).value();

    if (step_count <= 10)
    {
        std::cout << "Step " << step_count
                  << " at " << sc_time_stamp()
                  << std::endl;
    }
}

// Cache miss logging
void record_cache_miss(uint64_t address, bool store)
{
    ++miss_count;

    miss_log << miss_count << ","
             << current_time_ns << ","
             << step_count << ","
             << "0x" << std::hex << address
             << std::dec << ","
             << (store ? "Write" : "Read")
             << "\n";
}

SC_MODULE(Processor)
{
    sc_in<bool> clk;

    int spike_argc;
    char** spike_argv;
    int result = -1;

    void execute()
    {
        miss_log.open("cache_misses.csv");

        if (!miss_log.is_open())
        {
            std::cerr << "Cannot open cache log\n";
            sc_stop();
            return;
        }

        miss_log << "miss_id,time_ns,step,address,type\n";
        miss_log.flush();

        clock_event = &clk.posedge_event();

        systemc_clock_hook = synchronize_clock;
        systemc_cache_miss_hook = record_cache_miss;

        result = spike_main(spike_argc, spike_argv);

        systemc_clock_hook = nullptr;
        systemc_cache_miss_hook = nullptr;

        miss_log.close();

        std::cout << "Spike returned: "
                  << result << std::endl;

        std::cout << "Total scheduled steps: "
                  << step_count << std::endl;

        std::cout << "Total logged cache misses: "
                  << miss_count << std::endl;

        std::cout << "Final simulation time: "
                  << sc_time_stamp() << std::endl;

        sc_stop();
    }

    SC_CTOR(Processor)
    {
        SC_THREAD(execute);
        set_stack_size(8 * 1024 * 1024);
    }
};

int sc_main(int argc, char** argv)
{
    sc_clock clock("clock", 1, SC_NS);

    Processor cpu("cpu");

    cpu.clk(clock);
    cpu.spike_argc = argc;
    cpu.spike_argv = argv;

    sc_start();

    return cpu.result;
}

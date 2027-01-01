/**
 * The Forgotten Server - a free and open-source MMORPG server emulator
 * Copyright (C) 2017  Mark Samman <mark.samman@gmail.com>
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 2 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License along
 * with this program; if not, write to the Free Software Foundation, Inc.,
 * 51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA.
 */

#ifndef FS_TASKS_H_A66AC384766041E59DCA059DAB6E1976
#define FS_TASKS_H_A66AC384766041E59DCA059DAB6E1976

#include <atomic>
#include <chrono>
#include <condition_variable>
#include "thread_holder_base.h"
#include "enums.h"

const int DISPATCHER_TASK_EXPIRATION = 2000;
const auto SYSTEM_TIME_ZERO = std::chrono::system_clock::time_point(std::chrono::milliseconds(0));

class Task
{
	public:
		// DO NOT allocate this class on the stack
		explicit Task(std::function<void (void)>&& f) : func(std::move(f)) {}
		Task(uint32_t ms, std::function<void (void)>&& f) :
			expiration(std::chrono::system_clock::now() + std::chrono::milliseconds(ms)), func(std::move(f)) {}

		virtual ~Task() = default;
		void operator()() {
			func();
		}

		void setDontExpire() {
			expiration = SYSTEM_TIME_ZERO;
		}

		bool hasExpired() const {
			if (expiration == SYSTEM_TIME_ZERO) {
				return false;
			}
			return expiration < std::chrono::system_clock::now();
		}

	protected:
		// Expiration has another meaning for scheduler tasks,
		// then it is the time the task should be added to the
		// dispatcher
		std::chrono::system_clock::time_point expiration = SYSTEM_TIME_ZERO;
		std::function<void (void)> func;
};

Task* createTask(std::function<void (void)> f);
Task* createTask(uint32_t expiration, std::function<void (void)> f);

struct DispatcherPerfStats {
	uint64_t tasks = 0;
	uint64_t expired = 0;
	uint64_t totalUs = 0;
	uint64_t maxUs = 0;
	size_t maxQueue = 0;
	size_t curQueue = 0;
	uint64_t cycle = 0;
};

class Dispatcher : public ThreadHolder<Dispatcher> {
	public:
		void addTask(Task* task, bool push_front = false);

		void shutdown();

		uint64_t getDispatcherCycle() const {
			return dispatcherCycle;
		}

		DispatcherPerfStats consumePerfStats(bool reset = true) {
			DispatcherPerfStats stats;
			if (reset) {
				stats.tasks = perfTasks.exchange(0, std::memory_order_relaxed);
				stats.expired = perfExpired.exchange(0, std::memory_order_relaxed);
				stats.totalUs = perfTotalUs.exchange(0, std::memory_order_relaxed);
				stats.maxUs = perfMaxUs.exchange(0, std::memory_order_relaxed);
				stats.maxQueue = perfMaxQueue.exchange(0, std::memory_order_relaxed);
			} else {
				stats.tasks = perfTasks.load(std::memory_order_relaxed);
				stats.expired = perfExpired.load(std::memory_order_relaxed);
				stats.totalUs = perfTotalUs.load(std::memory_order_relaxed);
				stats.maxUs = perfMaxUs.load(std::memory_order_relaxed);
				stats.maxQueue = perfMaxQueue.load(std::memory_order_relaxed);
			}
			stats.curQueue = perfCurQueue.load(std::memory_order_relaxed);
			stats.cycle = dispatcherCycle;
			return stats;
		}

		void threadMain();

	protected:
		std::thread thread;
		std::mutex taskLock;
		std::condition_variable taskSignal;

		std::list<Task*> taskList;
		uint64_t dispatcherCycle = 0;
		std::atomic<uint64_t> perfTasks{0};
		std::atomic<uint64_t> perfExpired{0};
		std::atomic<uint64_t> perfTotalUs{0};
		std::atomic<uint64_t> perfMaxUs{0};
		std::atomic<size_t> perfMaxQueue{0};
		std::atomic<size_t> perfCurQueue{0};
};

extern Dispatcher g_dispatcher;

#endif

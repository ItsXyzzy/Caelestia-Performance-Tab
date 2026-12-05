pragma Singleton

import QtQuick
import Quickshell
import Caelestia as Shell
import Caelestia.Config
import Caelestia.Services as Services

Singleton {
    id: root

    property bool background: true
    property int refCount: 0

    readonly property bool active: background || refCount > 0
    readonly property int historyLength: 30
    readonly property alias cpu: cpuHistory
    readonly property alias gpu: gpuHistory

    Shell.CircularBuffer {
        id: cpuHistory

        capacity: root.historyLength + 1
    }

    Shell.CircularBuffer {
        id: gpuHistory

        capacity: root.historyLength + 1
    }

    LazyLoader {
        active: root.active && GlobalConfig.dashboard.performance.showCpu

        Services.ServiceRef {
            service: Services.Cpu
        }
    }

    LazyLoader {
        active: root.active && GlobalConfig.dashboard.performance.showGpu

        Services.ServiceRef {
            service: Services.Gpu
        }
    }

    LazyLoader {
        active: root.background && GlobalConfig.dashboard.performance.showNetwork

        Services.ServiceRef {
            service: Services.NetworkUsage
        }
    }

    Timer {
        interval: GlobalConfig.dashboard.resourceUpdateInterval
        running: root.active
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!isNaN(Services.Cpu.percentage))
                cpuHistory.push(Services.Cpu.percentage);
            if (!isNaN(Services.Gpu.percentage))
                gpuHistory.push(Services.Gpu.percentage);
        }
    }
}

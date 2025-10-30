package org.apache.thrift.benchmark.jobs;

public class Config {

    private static final String UNKNOWN_PLATFORM = "unknown_platform";

    private static Config singleton;

    private Config() {
    }

    public static Config getInstance() {
        if (singleton == null) {
            singleton = new Config();
        }
        return singleton;
    }

    public boolean printDetails() {
        return false;
    }

    public int numberOfWarmupIterations() {
        return 3000;
    }

    public int numberOfIterations() {
        return 6000;
    }

    public int pageSize() {
        return 2 * 1024 * 1024;
    }

    public int numberOfPagesToPreAllocate() {
        return 20;
    }

    public int numberOfBatches() {
        return 10;
    }

    public int numberOfRecordsToWrite() {
        return 3;
    }

    public int numberOfRecordsToRead() {
        return 3;
    }

    public String platformName() {
        return useCoarsePlatformName() ? coarsePlaftformName() : rawPlaftformName();
    }

    public String rawPlaftformName() {
        return System.getProperty("os.name") + " " + System.getProperty("os.arch");
    }

    public String coarsePlaftformName() {
        return getCoarsePlaftformName(rawPlaftformName());
    }

    private String getCoarsePlaftformName(String rawPlatformName) {
        String rawPlatformNameLowerCased = rawPlatformName.toLowerCase();
        if (rawPlatformNameLowerCased.contains("darwin") || rawPlatformNameLowerCased.contains("macbook")) {
            return "Darwin";
        }

        StringBuilder sb = new StringBuilder();
        if (rawPlatformNameLowerCased.contains("linux")) {
            sb.append("Linux");
        } else if (rawPlatformNameLowerCased.contains("windows")) {
            sb.append("Windows");
        } else {
            if (printDetails()) {
                System.out.println("Unsupported Platform Name: ${rawPlatformName}");
            }
            return UNKNOWN_PLATFORM;
        }

        sb.append("_");

        if (rawPlatformNameLowerCased.contains("x64") || rawPlatformNameLowerCased.contains("x86_64") ||
                rawPlatformNameLowerCased.contains("amd64")) {
            sb.append("x64");
        } else if (rawPlatformNameLowerCased.contains("arm")) {
            sb.append("ARM");
        } else {
            sb.append("unknown_arch");
        }

        return sb.toString();
    }

    public boolean useCoarsePlatformName() {
        return true;
    }
}

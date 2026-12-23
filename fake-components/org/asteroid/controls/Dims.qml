import QtQuick
pragma Singleton

QtObject {
    // Approximate the dimensions of the 640 px preview harness.
    function l(percent) {
        return percent * 6.4;
    }

}

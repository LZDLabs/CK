#include <Geode/Geode.hpp>
#include <Geode/modify/MenuLayer.hpp>

using namespace geode::prelude;

class $modify(LzMenuLayer, MenuLayer) {
    bool init() {
        // Always call the original first and bail out if it failed: the node is
        // half-constructed and touching its children would crash.
        if (!MenuLayer::init()) return false;

        // `init` runs every time the player returns to the menu; greet once.
        static bool greeted = false;
        if (!greeted && Mod::get()->getSettingValue<bool>("greet-on-menu")) {
            greeted = true;
            Notification::create("LZ Template loaded", NotificationIcon::Success)->show();
        }
        return true;
    }
};

$on_mod(Loaded) {
    log::info("{} {} loaded", Mod::get()->getName(), Mod::get()->getVersion());
}

// Adapted from KDE's exported layout; no personal desktop positions.
var plasma = getApiVersion(1);
var template = {
  "top": {
    "alignment": "center",
    "applets": [
      {
        "config": {
          "/": {
            "popupHeight": "401",
            "popupWidth": "620"
          }
        },
        "plugin": "org.cachyos.premium.launcher"
      },
      {
        "config": {
          "/": {
            "popupHeight": "400",
            "popupWidth": "560"
          }
        },
        "plugin": "org.kde.plasma.appmenu"
      },
      {
        "config": {
          "/General": {}
        },
        "plugin": "org.kde.plasma.panelspacer"
      },
      {
        "config": {
          "/": {
            "popupHeight": "499",
            "popupWidth": "350"
          }
        },
        "plugin": "org.cachyos.premium.clock"
      },
      {
        "config": {},
        "plugin": "org.kde.plasma.panelspacer"
      },
      {
        "config": {},
        "plugin": "org.kde.plasma.systemtray"
      },
      {
        "config": {
          "/General": {
            "actionsOrder": "lockScreen,switchUser,requestShutDown,requestReboot,requestLogout,requestLogoutScreen,suspendToRam,suspendToDisk"
          }
        },
        "plugin": "org.kde.plasma.lock_logout"
      },
      {
        "config": {
          "/": {
            "popupHeight": "664",
            "popupWidth": "440"
          }
        },
        "plugin": "org.cachyos.premium.controlcenter"
      },
      {
        "config": {
          "/": {
            "popupHeight": "362",
            "popupWidth": "410"
          }
        },
        "plugin": "org.cachyos.premium.notifications"
      }
    ],
    "config": {
      "/": {
        "formfactor": "2",
        "immutability": "1",
        "lastScreen": "0",
        "wallpaperplugin": "org.kde.image"
      }
    },
    "floating": true,
    "floatingApplets": false,
    "height": 2,
    "hiding": "normal",
    "lengthMode": "fill",
    "location": "top",
    "maximumLength": 85.33333333333333,
    "minimumLength": 85.33333333333333,
    "offset": 0,
    "opacity": "translucent"
  },
  "bottom": {
    "alignment": "center",
    "applets": [
      {
        "config": {
          "/": {
            "popupHeight": "461",
            "popupWidth": "432"
          },
          "/General": {
            "launchers": "applications:systemsettings.desktop,applications:org.kde.dolphin.desktop,applications:google-chrome.desktop,applications:discord.desktop,applications:org.kde.konsole.desktop"
          }
        },
        "plugin": "org.cachyos.premium.dock"
      }
    ],
    "config": {
      "/": {
        "formfactor": "2",
        "immutability": "1",
        "lastScreen": "0",
        "wallpaperplugin": "org.kde.image"
      }
    },
    "floating": true,
    "floatingApplets": false,
    "height": 4.444444444444445,
    "hiding": "dodgewindows",
    "lengthMode": "fit",
    "location": "bottom",
    "maximumLength": 85.33333333333333,
    "minimumLength": 85.33333333333333,
    "offset": 0,
    "opacity": "translucent"
  },
  "desktop": {
    "applets": [],
    "config": {
      "/": {
        "formfactor": "0",
        "immutability": "1",
        "wallpaperplugin": "org.kde.image"
      },
      "/Wallpaper/org.kde.image/General": {
        "Image": "",
        "SlidePaths": ""
      }
    },
    "wallpaperPlugin": "org.kde.image"
  }
};
var layout = {desktops: [], panels: [], serializationFormatVersion: "1"};
var wallpaper = userDataPath("data", "wallpapers/CachyOSPremium");
for (var i = 0; i < screenCount; ++i) {
    var d = JSON.parse(JSON.stringify(template.desktop));
    d.config["/"] .lastScreen = String(i);
    d.config["/Wallpaper/org.kde.image/General"].Image = "file://" + wallpaper + "/";
    d.config["/Wallpaper/org.kde.image/General"].SlidePaths = wallpaper;
    layout.desktops.push(d);
    [template.top, template.bottom].forEach(function(source) {
        var p = JSON.parse(JSON.stringify(source));
        p.config["/"].lastScreen = String(i);
        p.maximumLength = screenGeometry(i).width / (typeof gridUnit === "function" ? gridUnit() : gridUnit);
        p.minimumLength = p.maximumLength;
        if (i !== 0) p.applets = p.applets.filter(function(a) { return a.plugin !== "org.kde.plasma.systemtray"; });
        layout.panels.push(p);
    });
}
plasma.loadSerializedLayout(layout);

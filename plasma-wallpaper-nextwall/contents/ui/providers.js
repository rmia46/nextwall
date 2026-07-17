.pragma library

// API Provider Registry for NextWall
const Providers = {
    "Bing": {
        requiresKey: false,
        supportsFilter: false,
        url: function(cfg) {
            return "https://www.bing.com/HPImageArchive.aspx?format=js&idx=0&n=1&mkt=en-US";
        },
        parse: function(json) {
            if (!json || !json.images || json.images.length === 0) {
                throw new Error("Invalid Bing response format");
            }
            return "https://www.bing.com" + json.images[0].url;
        }
    },
    "Wallhaven": {
        requiresKey: false,
        supportsFilter: true,
        url: function(cfg) {
            var q = cfg.query ? encodeURIComponent(cfg.query) : "nature";
            return "https://wallhaven.cc/api/v1/search?q=" + q + "&purity=100&sorting=random";
        },
        parse: function(json) {
            if (!json || !json.data || json.data.length === 0) {
                throw new Error("No wallpapers found on Wallhaven");
            }
            var idx = Math.floor(Math.random() * json.data.length);
            return json.data[idx].path;
        }
    },
    "NASA": {
        requiresKey: true,
        supportsFilter: false,
        url: function(cfg) {
            var key = cfg.key ? cfg.key : "DEMO_KEY";
            var url = "https://api.nasa.gov/planetary/apod?api_key=" + key;
            if (cfg.isManualTrigger) {
                // If user skips, query a random APOD date from recent years (2015 to 2025)
                var start = new Date(2015, 0, 1).getTime();
                var end = new Date(2025, 11, 31).getTime();
                var randomDate = new Date(start + Math.random() * (end - start));
                var yyyy = randomDate.getFullYear();
                var mm = String(randomDate.getMonth() + 1).padStart(2, '0');
                var dd = String(randomDate.getDate()).padStart(2, '0');
                url += "&date=" + yyyy + "-" + mm + "-" + dd;
            }
            return url;
        },
        parse: function(json) {
            if (!json) {
                throw new Error("Invalid NASA APOD response");
            }
            var imgUrl = json.hdurl || json.url;
            if (!imgUrl) {
                throw new Error("No image URL found in NASA response");
            }
            return imgUrl;
        }
    },
    "Pixabay": {
        requiresKey: true,
        supportsFilter: true,
        url: function(cfg) {
            var key = cfg.key ? cfg.key : "";
            var q = cfg.query ? encodeURIComponent(cfg.query) : "nature";
            return "https://pixabay.com/api/?key=" + key + "&q=" + q + "&image_type=photo&orientation=horizontal&editors_choice=true";
        },
        parse: function(json) {
            if (!json || !json.hits || json.hits.length === 0) {
                throw new Error("No images found on Pixabay");
            }
            var idx = Math.floor(Math.random() * json.hits.length);
            return json.hits[idx].largeImageURL;
        }
    },
    "Unsplash": {
        requiresKey: true,
        supportsFilter: true,
        url: function(cfg) {
            var key = cfg.key ? cfg.key : "";
            var q = cfg.query ? encodeURIComponent(cfg.query) : "nature";
            return "https://api.unsplash.com/photos/random?client_id=" + key + "&query=" + q + "&orientation=landscape";
        },
        parse: function(json) {
            if (!json || !json.urls) {
                throw new Error("Invalid Unsplash response format");
            }
            return json.urls.full || json.urls.regular;
        }
    },
    "Pexels": {
        requiresKey: true,
        supportsFilter: true,
        url: function(cfg) {
            var q = cfg.query ? encodeURIComponent(cfg.query) : "nature";
            return "https://api.pexels.com/v1/search?query=" + q + "&orientation=landscape&per_page=40";
        },
        headers: function(cfg) {
            return {
                "Authorization": cfg.key ? cfg.key : ""
            };
        },
        parse: function(json) {
            if (!json || !json.photos || json.photos.length === 0) {
                throw new Error("No photos found on Pexels");
            }
            var idx = Math.floor(Math.random() * json.photos.length);
            return json.photos[idx].src.original;
        }
    }
};

function getProvider(name) {
    return Providers[name] || null;
}

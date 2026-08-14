const Topics = [
    "Nature",
    "Mountains",
    "Forest",
    "Ocean",
    "Space",
    "Architecture",
    "City",
    "Cars",
    "Abstract"
];

function buildEndpoint(userKey, topic) {
    var query = topic ? encodeURIComponent(topic.toLowerCase()) : "nature";
    return "https://pixabay.com/api/?key=" + encodeURIComponent(userKey) + 
           "&q=" + query + 
           "&image_type=photo&orientation=horizontal&per_page=30&safesearch=true";
}

function parseImages(json) {
    if (!json || !json.hits || !Array.isArray(json.hits)) {
        return [];
    }
    var urls = [];
    for (var i = 0; i < json.hits.length; i++) {
        if (json.hits[i] && json.hits[i].largeImageURL) {
            urls.push(json.hits[i].largeImageURL);
        }
    }
    return urls;
}

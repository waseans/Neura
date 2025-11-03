import os
import re
from collections import Counter
from googleapiclient.discovery import build
from dotenv import load_dotenv
import requests
from bs4 import BeautifulSoup
import urllib.parse

# ------------------- Load .env ------------------- #
load_dotenv()
YOUTUBE_API_KEY = os.getenv("YOUTUBE_API_KEY")

if not YOUTUBE_API_KEY:
    raise ValueError("🚨 YOUTUBE_API_KEY not found in .env")

# ------------------- Initialize YouTube API ------------------- #
youtube = build('youtube', 'v3', developerKey=YOUTUBE_API_KEY)

# ------------------- Functions ------------------- #
def extract_keywords(transcript: str, main_title: str, top_n=3):
    """Extract top N important keywords from transcript excluding main title words"""
    words = re.findall(r'\b\w{4,}\b', transcript.lower())
    main_title_words = set(main_title.lower().split())
    filtered = [w for w in words if w not in main_title_words]
    freq = Counter(filtered)
    return [w for w, _ in freq.most_common(top_n)]

def search_youtube(query: str, max_results=1):
    """Search YouTube and return video info: title, url, thumbnail"""
    request = youtube.search().list(
        part="snippet",
        q=query,
        type="video",
        maxResults=max_results,
        order="relevance"
    )
    response = request.execute()
    videos = []
    for item in response.get("items", []):
        video_id = item["id"]["videoId"]
        title = item["snippet"]["title"]
        thumbnail = item["snippet"]["thumbnails"]["high"]["url"]
        url = f"https://www.youtube.com/watch?v={video_id}"
        videos.append({
            "title": title,
            "url": url,
            "thumbnail": thumbnail
        })
    return videos

def search_duckduckgo_links(query: str, max_results=3):
    """Scrape DuckDuckGo for top links related to a query and decode redirects"""
    url = f"https://html.duckduckgo.com/html/?q={query}"
    headers = {
        "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) "
                      "AppleWebKit/537.36 (KHTML, like Gecko) "
                      "Chrome/114.0.0.0 Safari/537.36"
    }
    resp = requests.get(url, headers=headers)
    soup = BeautifulSoup(resp.text, "html.parser")
    links = []
    results = soup.find_all("a", {"class": "result__a"}, limit=max_results)
    for r in results:
        title = r.get_text()
        href = r["href"]
        # Decode the actual destination from the redirect
        parsed = urllib.parse.urlparse(href)
        qs = urllib.parse.parse_qs(parsed.query)
        actual_url = qs.get("uddg", [href])[0]  # fallback to href if not found
        links.append({"title": title, "url": actual_url})
    return links

# ------------------- Main ------------------- #
if __name__ == "__main__":
    transcript = """
    Data structure and algorithm is fundamental in computer science.
    Understanding arrays, linked lists, trees, graphs, and sorting algorithms
    is essential for efficient coding and problem solving.
    """
    main_title = "DSA In Python"

    print("🎯 Main Title:", main_title)

    # Step 1: Main YouTube video
    main_video = search_youtube(main_title)[0]
    print("\n📌 Main Video:")
    print(main_video)

    # Step 2: Keywords
    keywords = extract_keywords(transcript, main_title, top_n=3)
    print("\n🔑 Keywords for other videos:", keywords)

    # Step 3: Other YouTube videos
    other_videos = []
    print("\n🎥 Other Helpful Videos:")
    for kw in keywords:
        vids = search_youtube(kw)
        if vids:
            other_videos.append(vids[0])
            print(vids[0])

    helpful_videos = [main_video] + other_videos[:2]  # top 3
    print("\n✅ Helpful Videos ready for Flutter JSON:")
    print(helpful_videos)

    # Step 4: Important Web Links (top 3) via DuckDuckGo
    important_links = search_duckduckgo_links(main_title, max_results=3)
    print("\n🌐 Important Links (Blogs, Articles, Posts):")
    print(important_links)

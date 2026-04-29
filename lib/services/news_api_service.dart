// lib/services/news_api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article.dart';

class NewsApiService {
  // Using GNews free API — replace with your own API key
  // Get free key at: https://gnews.io/
  static const String _apiKey = 'fc560d36799f5605d2ae4cd6aba666b1';
  static const String _baseUrl = 'https://gnews.io/api/v4';

  // Fallback mock data if API key is not set
  static const bool _useMock = false; // Set to false when you have an API key

  Future<List<Article>> fetchTopHeadlines({int page = 1, int pageSize = 10}) async {
    if (_useMock || _apiKey == 'YOUR_GNEWS_API_KEY') {
      return _getMockArticles(page: page, pageSize: pageSize);
    }

    try {
      final uri = Uri.parse(
        '$_baseUrl/top-headlines?lang=en&country=us&max=$pageSize&page=$page&token=$_apiKey',
      );

      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final articles = (data['articles'] as List)
            .map((json) => Article.fromJson(_mapGNewsToNewsApi(json)))
            .toList();
        return articles;
      } else {
        throw Exception('API Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to fetch news: $e');
    }
  }

  // Map GNews format to our standard format
  Map<String, dynamic> _mapGNewsToNewsApi(Map<String, dynamic> gnews) {
    return {
      'title': gnews['title'],
      'description': gnews['description'],
      'content': gnews['content'],
      'urlToImage': gnews['image'],
      'source': {'name': gnews['source']?['name'] ?? 'Unknown'},
      'publishedAt': gnews['publishedAt'],
      'url': gnews['url'],
    };
  }

  // Mock articles for demo / when no API key is configured
  List<Article> _getMockArticles({int page = 1, int pageSize = 10}) {
    final allMock = _mockData();
    final start = (page - 1) * pageSize;
    final end = (start + pageSize).clamp(0, allMock.length);
    if (start >= allMock.length) return [];
    return allMock.sublist(start, end);
  }

  List<Article> _mockData() {
    return [
      Article(
        id: 'article_001',
        title: 'AI Revolution: ChatGPT Surpasses 200 Million Users Worldwide',
        description:
        'OpenAI reports that ChatGPT has reached a remarkable milestone, crossing 200 million weekly active users, doubling from last year.',
        content:
        'OpenAI reports that ChatGPT has reached a remarkable milestone, crossing 200 million weekly active users, doubling from last year. This incredible growth reflects the rapid adoption of artificial intelligence tools across businesses, education, and personal use globally. Experts say the surge is driven by improvements in accuracy, multimodal capabilities, and enterprise integrations. The company also announced new partnerships with major corporations to embed AI assistants into workplace tools. Critics, however, raise concerns about job displacement and the ethical implications of such widespread AI dependency. Overall sentiment among investors remains highly optimistic as OpenAI continues to dominate the generative AI market.',
        urlToImage:
        'https://images.unsplash.com/photo-1677442136019-21780ecad995?w=800',
        sourceName: 'TechCrunch',
        publishedAt: '2026-04-28T10:00:00Z',
        url: 'https://techcrunch.com/ai-revolution',
      ),
      Article(
        id: 'article_002',
        title: 'Stock Market Plunges Amid Recession Fears and Trade Tensions',
        description:
        'Global markets saw massive selloffs as investors panicked over rising inflation, trade war escalation, and disappointing jobs data.',
        content:
        'Global markets saw massive selloffs Tuesday as investors reacted with fear and uncertainty to a combination of rising inflation figures, escalating trade disputes, and disappointing employment data. The Dow Jones fell nearly 800 points in early trading, while the S&P 500 dropped 3.2%. Analysts warned that the worst may not be over, as central banks signal hesitancy about further rate cuts. Small businesses are struggling with supply chain disruptions, and consumer confidence hit a two-year low. Many economists are now predicting a potential recession by late 2026. Governments around the world are under increasing pressure to take decisive action to stabilize their economies and protect vulnerable workers.',
        urlToImage:
        'https://images.unsplash.com/photo-1611974789855-9c2a0a7236a3?w=800',
        sourceName: 'Reuters',
        publishedAt: '2026-04-27T14:30:00Z',
        url: 'https://reuters.com/markets-plunge',
      ),
      Article(
        id: 'article_003',
        title: 'New Cancer Drug Shows Promising Results in Clinical Trials',
        description:
        'A breakthrough immunotherapy treatment has shown a 78% success rate in stage 3 trials, offering new hope for patients.',
        content:
        'Scientists at Johns Hopkins University have announced breakthrough results from Phase 3 clinical trials of a new immunotherapy drug targeting pancreatic cancer, one of the most difficult cancers to treat. The treatment, which uses engineered T-cells to attack tumor cells, showed a 78% response rate in patients who had previously failed other therapies. Researchers described the results as extraordinarily encouraging and life-changing for patients and families. The FDA has granted the drug priority review status, which could lead to approval within months. Patient advocacy groups celebrated the news, calling it a moment of genuine hope. The drug could potentially be adapted for other cancer types in future research.',
        urlToImage:
        'https://images.unsplash.com/photo-1579154204601-01588f351e67?w=800',
        sourceName: 'Nature Medicine',
        publishedAt: '2026-04-26T09:15:00Z',
        url: 'https://nature.com/cancer-drug-trial',
      ),
      Article(
        id: 'article_004',
        title: 'Climate Summit Ends Without Agreement on Emissions Targets',
        description:
        'World leaders failed to reach a consensus on reducing carbon emissions, drawing harsh criticism from environmental groups.',
        content:
        'The 2026 International Climate Summit concluded in Geneva on Friday with no binding agreement on new carbon emission reduction targets. Negotiations broke down over disputes between developed and developing nations regarding financial support and technology transfer. Environmental groups expressed deep frustration and anger at the outcome, calling it a catastrophic failure of global leadership. Scientists warn that without immediate and decisive action, global temperatures could exceed the critical 1.5°C threshold by 2030. Protesters gathered outside the summit venue for the third consecutive day, demanding accountability. Several smaller nations threatened to pursue independent climate policies, while major emitters continued to delay their commitments to net-zero goals.',
        urlToImage:
        'https://images.unsplash.com/photo-1504711434969-e33886168f5c?w=800',
        sourceName: 'BBC News',
        publishedAt: '2026-04-25T16:45:00Z',
        url: 'https://bbc.com/climate-summit',
      ),
      Article(
        id: 'article_005',
        title: 'Pakistan Wins Asia Cup Cricket Championship in Thrilling Final',
        description:
        'Pakistan defeated India by 5 wickets in a nail-biting final to claim the Asia Cup title for a record sixth time.',
        content:
        'Pakistan clinched the Asia Cup title for a record sixth time after a breathtaking final against India in Colombo. Chasing a target of 243 runs, Pakistan completed the chase with 2 balls to spare thanks to a brilliant century from their young star batsman. The crowd erupted in celebration as Pakistan crossed the finish line, and the entire nation rejoiced. Captain Babar Azam praised the team\'s resilience and fighting spirit throughout the tournament. The victory sparked celebrations across Pakistani cities with fireworks and street parades. Cricket experts called it one of the greatest Asia Cup finals in history, with both teams putting on a magnificent display of skill, passion, and teamwork throughout the game.',
        urlToImage:
        'https://images.unsplash.com/photo-1540747913346-19212a4b423d?w=800',
        sourceName: 'ESPN Cricinfo',
        publishedAt: '2026-04-24T20:00:00Z',
        url: 'https://espncricinfo.com/asia-cup-final',
      ),
      Article(
        id: 'article_006',
        title: 'SpaceX Launches First Crewed Mars Mission in Historic Milestone',
        description:
        'SpaceX successfully launched the first crewed mission to Mars, with four astronauts aboard the Starship Dragon capsule.',
        content:
        'SpaceX made history on Sunday with the launch of its first crewed mission to Mars, sending four astronauts on a seven-month journey to the red planet. The Starship Dragon capsule lifted off from Cape Canaveral at 6:47 AM Eastern Time to thunderous applause from thousands of spectators who had gathered to witness the momentous event. Elon Musk called it the most exciting day in human history. The astronauts will conduct extensive scientific experiments, test habitat modules, and lay the groundwork for a permanent human presence on Mars. NASA provided technical support while several international space agencies expressed admiration and shared excitement about humanity expanding its footprint beyond Earth.',
        urlToImage:
        'https://images.unsplash.com/photo-1516849677043-ef67c9557e16?w=800',
        sourceName: 'Space.com',
        publishedAt: '2026-04-23T06:47:00Z',
        url: 'https://space.com/spacex-mars-launch',
      ),
      Article(
        id: 'article_007',
        title: 'Global Cybersecurity Breach Exposes Data of 50 Million Users',
        description:
        'A massive cyberattack targeted financial institutions across 12 countries, leaking sensitive personal and banking data.',
        content:
        'A sophisticated cyberattack attributed to state-sponsored hackers compromised the personal and financial data of over 50 million users across major banks in 12 countries. The breach exposed names, account numbers, credit card details, and social security numbers. Security experts described it as one of the most damaging breaches in history. Authorities in the US, UK, and EU launched emergency investigations and urged citizens to monitor their accounts for suspicious activity. Several major banks temporarily suspended online services as a precaution. The incident reignited fierce debate about cybersecurity regulations and the urgent need for stronger international cooperation to combat digital threats and protect individuals from devastating financial harm.',
        urlToImage:
        'https://images.unsplash.com/photo-1550751827-4bd374c3f58b?w=800',
        sourceName: 'The Guardian',
        publishedAt: '2026-04-22T11:30:00Z',
        url: 'https://theguardian.com/cybersecurity-breach',
      ),
      Article(
        id: 'article_008',
        title: 'Renewable Energy Now Powers 40% of Global Electricity',
        description:
        'A landmark report shows solar and wind power have crossed 40% of global electricity generation, a historic milestone.',
        content:
        'A comprehensive report by the International Energy Agency revealed that renewable energy sources now account for more than 40% of global electricity generation, marking a historic turning point in the transition away from fossil fuels. Solar panels and wind turbines have become the cheapest sources of electricity in history, driving massive investment worldwide. Countries like Germany, Denmark, and Australia are leading the transformation. The report praised massive government subsidies, technological improvements, and growing public awareness as key drivers. Analysts expressed optimism that the world could achieve carbon-neutral electricity grids by 2040. The milestone was celebrated by environmental advocates as proof that clean energy solutions are not only viable but thriving.',
        urlToImage:
        'https://images.unsplash.com/photo-1466611653911-95081537e5b7?w=800',
        sourceName: 'IEA Report',
        publishedAt: '2026-04-21T08:00:00Z',
        url: 'https://iea.org/renewable-milestone',
      ),
      Article(
        id: 'article_009',
        title: 'Flutter 4.0 Released with Revolutionary Performance Improvements',
        description:
        'Google announced Flutter 4.0 with native compilation, improved rendering engine, and groundbreaking cross-platform features.',
        content:
        'Google officially released Flutter 4.0, marking a major leap forward for cross-platform mobile development. The new version features a completely redesigned rendering engine that delivers native-level performance across iOS, Android, web, and desktop platforms. Developers praised the significantly improved compilation speeds and reduced app sizes. The release also introduces a revolutionary new state management system and enhanced developer tooling. Flutter\'s community, now exceeding 5 million developers globally, erupted with excitement on social media. Google announced that Flutter is now used in over 1 million apps on the Play Store. Tech companies worldwide are accelerating their adoption of Flutter for building high-quality, beautiful applications efficiently.',
        urlToImage:
        'https://images.unsplash.com/photo-1555949963-aa79dcee981c?w=800',
        sourceName: 'Google Developers',
        publishedAt: '2026-04-20T12:00:00Z',
        url: 'https://developers.google.com/flutter-4',
      ),
      Article(
        id: 'article_010',
        title: 'Devastating Earthquake Strikes Turkey, Thousands Displaced',
        description:
        'A 7.8 magnitude earthquake struck southeastern Turkey, causing widespread destruction and displacing over 50,000 residents.',
        content:
        'A powerful 7.8 magnitude earthquake struck southeastern Turkey early Monday morning, causing catastrophic damage in several provinces and leaving tens of thousands of people homeless. Emergency rescue teams from across Turkey and neighboring countries rushed to the scene to search for survivors trapped beneath collapsed buildings. The death toll has risen to over 300 with thousands more injured. International aid organizations mobilized immediately, sending emergency relief supplies, medical personnel, and rescue equipment. The Turkish government declared a state of emergency in affected regions. Heart-wrenching scenes of families searching for missing loved ones filled news channels globally. World leaders extended their condolences and pledged immediate support for the humanitarian crisis unfolding in the devastated region.',
        urlToImage:
        'https://images.unsplash.com/photo-1547683905-f686c993aae5?w=800',
        sourceName: 'Al Jazeera',
        publishedAt: '2026-04-19T04:22:00Z',
        url: 'https://aljazeera.com/turkey-earthquake',
      ),
      Article(
        id: 'article_011',
        title: 'Nobel Prize in Medicine Awarded for Alzheimer\'s Breakthrough',
        description:
        'Researchers who identified the protein mechanism behind Alzheimer\'s progression have been awarded the Nobel Prize in Medicine.',
        content:
        'The Nobel Committee awarded this year\'s Prize in Medicine to three scientists whose groundbreaking research uncovered the exact protein folding mechanism responsible for the progression of Alzheimer\'s disease. Their work opens the door to targeted therapies that could potentially halt or even reverse cognitive decline. The scientific community responded with overwhelming enthusiasm, calling the discovery transformative and long-overdue. Millions of families affected by Alzheimer\'s around the world expressed profound gratitude and renewed hope. Pharmaceutical companies immediately announced accelerated drug development programs based on the laureates\' findings. The discovery could also have implications for understanding other neurodegenerative diseases such as Parkinson\'s and ALS.',
        urlToImage:
        'https://images.unsplash.com/photo-1582719471384-894fbb16e074?w=800',
        sourceName: 'Nobel Foundation',
        publishedAt: '2026-04-18T13:00:00Z',
        url: 'https://nobelprize.org/alzheimers',
      ),
      Article(
        id: 'article_012',
        title: 'Water Crisis Worsens in Sub-Saharan Africa as Drought Continues',
        description:
        'Prolonged droughts have left over 60 million people in Sub-Saharan Africa without access to clean drinking water.',
        content:
        'A severe and prolonged drought has pushed over 60 million people in Sub-Saharan Africa into a critical water shortage, humanitarian agencies reported Tuesday. Rivers and reservoirs have dried up across five countries, forcing women and children to walk miles daily in dangerous conditions to fetch water. International aid organizations issued urgent appeals for emergency funding, warning that the situation could deteriorate into a full-scale humanitarian catastrophe within weeks. Local governments, overwhelmed by the scale of the crisis, are struggling to coordinate relief efforts. Children are suffering from dehydration, malnutrition, and waterborne diseases at alarming rates. Experts point to climate change, poor infrastructure investment, and political instability as the root causes of this worsening disaster affecting the region.',
        urlToImage:
        'https://images.unsplash.com/photo-1541544537887-f7eacb4c9ef2?w=800',
        sourceName: 'UNICEF',
        publishedAt: '2026-04-17T09:00:00Z',
        url: 'https://unicef.org/water-crisis-africa',
      ),
    ];
  }
}

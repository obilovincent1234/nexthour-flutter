import '/models/genre_model.dart';
import 'Subtitles.dart';
import 'episode.dart';

class Season {
  Season(
      {this.id,
      this.tvSeriesId,
      this.tmdbId,
      this.seasonNo,
      this.tmdb,
      this.publishYear,
      this.thumbnail,
      this.poster,
      this.actorId,
      this.aLanguage,
      this.subtitle,
      this.subtitles,
      this.detail,
      this.featured,
      this.type,
      this.createdAt,
      this.updatedAt,
      this.episodes,
      this.actorList,
      this.directorList,
      this.audiosList,
      this.actor,
      this.strailerUrl,
      this.free,
      this.ppv,
      this.price,
      this.offerPrice,
      this.hours,
      this.rentActive,
      this.currencyCode});

  dynamic id;
  dynamic tvSeriesId;
  String? tmdbId;
  dynamic seasonNo;
  Tmdb? tmdb;
  String? publishYear;
  String? thumbnail;
  dynamic poster;
  String? actorId;
  dynamic aLanguage;
  dynamic subtitle;
  Subtitles1? subtitles;
  String? detail;
  dynamic featured;
  SeasonType? type;
  DateTime? createdAt;
  DateTime? updatedAt;
  List<Episode>? episodes;
  List<Actor?>? actorList;
  List<Director>? directorList;
  List<String?>? audiosList;
  List<String>? actor;
  String? strailerUrl;
  dynamic free;
  dynamic ppv;
  dynamic price;
  dynamic offerPrice;
  dynamic hours;
  dynamic rentActive;
  dynamic currencyCode;

  factory Season.fromJson(Map<String, dynamic> json) => Season(
      id: json["id"],
      tvSeriesId: json["tv_series_id"],
      tmdbId: json["tmdb_id"],
      seasonNo: json["season_no"],
      tmdb: tmdbValues.map[json["tmdb"]],
      publishYear: json["publish_year"],
      thumbnail: json["thumbnail"],
      poster: json["poster"],
      actorId: json["actor_id"] == "" ? null : json["actor_id"],
      aLanguage: json["a_language"],
      subtitle: json["subtitle"],
      subtitles: Subtitles1.fromJson(json["subtitles"]),
      detail: json["detail"],
      featured: json["featured"],
      type: seasonTypeValues.map[json["type"]],
      createdAt: DateTime.parse(json["created_at"]),
      updatedAt: DateTime.parse(json["updated_at"]),
      episodes: json["episodes"] == null
          ? null
          : List<Episode>.from(
              json["episodes"].map((x) => Episode.fromJson(x))),
      strailerUrl: json["trailer_url"],
      free: json["free"] == null ? null : json["free"],
      ppv: json["ppv"] == null ? null : json["ppv"],
      price: json["price"] == null ? null : json["price"],
      offerPrice: json["offer_price"] == null ? null : json["offer_price"],
      hours: json["hours"] == null ? null : json["hours"],
      rentActive: json["rent_active"] == null ? null : json["rent_active"],
      currencyCode:
          json["currency_code"] == null ? null : json["currency_code"]);

  Map<String, dynamic> toJson() => {
        "id": id,
        "tv_series_id": tvSeriesId,
        "tmdb_id": tmdbId,
        "season_no": seasonNo,
        "tmdb": tmdb == null ? null : tmdbValues.reverse![tmdb!],
        "publish_year": publishYear,
        "thumbnail": thumbnail,
        "poster": poster,
        "actor_id": actorId,
        "a_language": aLanguage,
        "subtitle": subtitle,
        "subtitles": subtitles,
        "detail": detail,
        "featured": featured,
        "type": seasonTypeValues.reverse![type],
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "episodes": episodes == null
            ? null
            : List<dynamic>.from(episodes!.map((x) => x.toJson())),
        "trailer_url": strailerUrl,
        "free": free == null ? null : free,
        "ppv": ppv == null ? null : ppv,
        "price": price == null ? null : price,
        "offer_price": offerPrice == null ? null : offerPrice,
        "hours": hours == null ? null : hours,
        "rent_active": rentActive == null ? null : rentActive,
        "currency_code": currencyCode == null ? null : currencyCode
      };
}

enum SeasonType { S }

final seasonTypeValues = EnumValues({"S": SeasonType.S});

class EnumValues<T> {
  Map<String, T> map;
  Map<T, String>? reverseMap;

  EnumValues(this.map);

  Map<T, String>? get reverse {
    if (reverseMap == null) {
      reverseMap = map.map((k, v) => new MapEntry(v, k));
    }
    return reverseMap;
  }
}

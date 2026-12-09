class ReportSetting {

  final int styleId;

  final int restaurantId;

  final String key;

  final String label;

  final String type;

  final String? options;

  String value;

  ReportSetting({

    required this.styleId,

    required this.restaurantId,

    required this.key,

    required this.label,

    required this.type,

    this.options,

    required this.value,

  });

  factory ReportSetting.fromJson(
      Map<String, dynamic> json,
      ) {

    return ReportSetting(

      styleId: int.parse(
        json["styleId"].toString(),
      ),

      restaurantId: int.parse(
        json["restaurantId"].toString(),
      ),

      key: json["key"].toString(),

      label: json["label"].toString(),

      type: json["type"].toString(),

      options: json["options"]?.toString(),

      value: json["value"].toString(),

    );

  }

  Map<String, dynamic> toJson() {

    return {

      "styleId": styleId,

      "restaurantId": restaurantId,

      "key": key,

      "label": label,

      "type": type,

      "options": options,

      "value": value,

    };

  }

  ReportSetting copyWith({

    int? styleId,

    int? restaurantId,

    String? key,

    String? label,

    String? type,

    String? options,

    String? value,

  }) {

    return ReportSetting(

      styleId: styleId ?? this.styleId,

      restaurantId:
      restaurantId ?? this.restaurantId,

      key: key ?? this.key,

      label: label ?? this.label,

      type: type ?? this.type,

      options: options ?? this.options,

      value: value ?? this.value,

    );

  }

}
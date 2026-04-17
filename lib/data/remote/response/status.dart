enum Status { loading, completed, error, none }

final map = {
  "Result": 1,
  "Remarks": "Activity fetched successfully",
  "DataList": [
    {
      "ActivityId": 43,
      "UserId": 1,
      "ActivityDetails": {
        "zoneIds": [1, 2, 3, 4],
        "stateIds": [1, 2, 3, 4],
        "CityId": null,
        "ActivityType": "item",
        "Budget": 1234.00,
        "AttachmentPath": "Screenshot 2026-03-18 at 11.48.07\u202FAM.png",
        "Field1": null,
        "Field2": null,
        "Field3": null,
      },
      "SelectedZones": [
        {
          "ZoneId": 1,
          "ZoneName": "South",
          "States": [
            {"StateId": 1, "StateName": "Kerala"},
            {"StateId": 2, "StateName": "TamilNadu"},
            {"StateId": 3, "StateName": "Karnataka"},
          ],
        },
        {
          "ZoneId": 2,
          "ZoneName": "North",
          "States": [
            {"StateId": 4, "StateName": "Telangana"},
          ],
        },
        {"ZoneId": 3, "ZoneName": "East", "States": null},
        {"ZoneId": 4, "ZoneName": "West", "States": null},
      ],
      "ItemList": [
        {
          "ItemId": 44,
          "ItemCodeId": 4,
          "ItemCode": "77847498",
          "ItemDescription": " Exo Branded Cap",
          "Quantity": 10.00,
          "Uom": "nos",
          "Field1": "",
          "depoIds": [1],
          "deposByState": [
            {
              "StateId": 1,
              "StateName": "Kerala",
              "depos": [
                {"DepoId": 1, "DepoName": "Kochi"},
              ],
            },
          ],
        },
      ],
    },
  ],
};

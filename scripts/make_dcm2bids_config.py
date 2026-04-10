import json

# OG 160 um run:
descriptions = []


channels = {
    "A": "1",
    "B": "2",
    "COMB": ""
}

parts = {
    "mag": ["ORIGINAL", "PRIMARY", "M", "ND", "MAGNITUDE"],
    "phase": ["ORIGINAL", "PRIMARY", "P", "ND", "PHASE"]
}

series = "a_gre_exvivo_160um_TR80"


for channel_label, coil in channels.items():
    for echo in range(1, 4):
        for part, imagetype in parts.items():
            entry = {
                "datatype": "anat",
                "suffix": "FLASH",
                "custom_entities": f"acq-channel{channel_label}x160um_echo-{echo}_part-{part}",
                "criteria": {
                    "SeriesDescription": series,
                    "ImageType": imagetype,
                    "EchoNumber": str(echo),
                    "CoilString": coil
                }
            }
            descriptions.append(entry)


# # For lowres test run:
# series = "a_gre_exvivo_500um_TR80_10e"


# channels = {
#     "A": "1",
#     "B": "2",
#     "COMB": ""
# }


# parts = {
#     "mag": ["ORIGINAL", "PRIMARY", "M", "ND", "MAGNITUDE"],
#     "phase": ["ORIGINAL", "PRIMARY", "P", "ND", "PHASE"]
# }

# for channel_label, coil in channels.items():
#     for echo in range(1, 11):
#         for part, imagetype in parts.items():
#             entry = {
#                 "datatype": "anat",
#                 "suffix": "FLASH",
#                 "custom_entities": f"acq-channel{channel_label}x500um_echo-{echo}_part-{part}",
#                 "criteria": {
#                     "SeriesDescription": series,
#                     "ImageType": imagetype,
#                     "EchoNumber": str(echo),
#                     "CoilString": coil
#                 }
#             }
#             descriptions.append(entry)

full_dict = {"descriptions": descriptions}



# # For lowres test run:
# series = "a_gre_exvivo_750um_TR120_*"


# channels = {
#     "A": "1",
#     "B": "2",
#     "COMB": ""
# }



# parts = {
#     "mag": ["ORIGINAL", "PRIMARY", "M", "DIS2D", "MAGNITUDE"],
#     "phase": ["ORIGINAL", "PRIMARY", "P", "DIS2D", "PHASE"]
# }

# for channel_label, coil in channels.items():
#     for echo in range(1, 9):
#         for part, imagetype in parts.items():
#             entry = {
#                 "datatype": "anat",
#                 "suffix": "FLASH",
#                 "custom_entities": f"acq-channel{channel_label}x750um_echo-{echo}_part-{part}",
#                 "criteria": {
#                     "SeriesDescription": series,
#                     "ImageType": imagetype,
#                     "EchoNumber": str(echo),
#                     "CoilString": coil
#                 }
#             }
#             descriptions.append(entry)

# full_dict = {"descriptions": descriptions}


# Write to file
with open("/project/ftdc_volumetric/pmc_exvivo/scripts/ex_vivo_preproc/scripts/a_gre_config.json", "w") as f:
    json.dump(full_dict, f, indent=2)


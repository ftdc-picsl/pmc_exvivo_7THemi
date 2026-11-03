import SimpleITK as sitk
import argparse
import numpy as np
import json
import math
import sys

def get_echo_time(json_file_name):
    with open(json_file_name, 'r') as file:
        data = json.load(file)
    echo_time = data['EchoTime']
    return(echo_time)

def create_t2star(
        fn_echo1: str, 
        fn_echo1time: float,
        fn_echo3: str,
        fn_echo3time: float,
        fn_output):
    print(fn_echo1)
    e1 = sitk.ReadImage(fn_echo1)
    e3 = sitk.ReadImage(fn_echo3)

    echo_time_diff = fn_echo3time - fn_echo1time

    echo_div = e1/e3
    ln_echo_div = sitk.Log(echo_div)

    t2star_image = echo_time_diff / ln_echo_div

    # Save the reoriented image
    sitk.WriteImage(t2star_image, fn_output)


if __name__ == '__main__':

    # Read the parameters
    parser = argparse.ArgumentParser(description="Apply reorientation to a second co-registered modality")
    parser.add_argument('-echo1_image', type=str, help="echo 1 nii")
    parser.add_argument('-echo1_json', type=str, help="echo 1 json")
    parser.add_argument('-echo3_image', type=str, help="echo 3 nii")
    parser.add_argument('-echo3_json', type=str, help="echo 3 json")
    parser.add_argument('-t2star_name', type=str, help="output name of t2star file")
    args = parser.parse_args()

    echo1time = get_echo_time(args.echo1_json)
    echo3time = get_echo_time(args.echo3_json)
    print(echo1time)
    print(echo3time)
    create_t2star(args.echo1_image, echo1time, args.echo3_image, echo3time, args.t2star_name)
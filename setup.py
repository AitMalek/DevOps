from setuptools import setup, find_packages


setup(
name='pydevops-suite',
version='0.1.0',
description='PyDevOps Suite - Consolidation Python DevOps',
packages=find_packages(exclude=("tests",)),
include_package_data=True,
install_requires=[
'fastapi', 'uvicorn', 'psutil', 'pydantic'
],
)
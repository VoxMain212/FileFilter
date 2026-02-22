from watchdog.observers import Observer
from watchdog.events import FileSystemEventHandler
from typing import List, Dict
import os
import time
import json


class Condition:
    file_ext: str
    in_folder: str
    out_folder: str

    def __init__(self, file_ext: str, in_folder: str, out_folder):
        self.file_ext = file_ext
        self.in_folder = in_folder
        self.out_folder = out_folder
        self.__check_out()

    def check_in(self):
        for file in os.listdir(os.path.expanduser(self.in_folder)):
            if not file.endswith(self.file_ext):
                continue
            os.rename(os.path.expanduser(self.in_folder)+f"/{file}",
            os.path.expanduser(self.out_folder)+f"/{file}")

    def __check_out(self):
        if not os.path.exists(os.path.expanduser(self.out_folder)):
            os.mkdir(os.path.expanduser(self.out_folder))

    def to_dict(self):
        return {
            'ext': self.file_ext,
            'in_folder': self.in_folder,
            'out_folder': self.out_folder
        }


class ConditionManager:
    conditions: List[Condition]
    
    def __init__(self):
        self.conditions = []
        self.__load()

    def add_condition(self, ext: str, out_folder: str, in_folder: str = "~/Downloads/"):
        new_condition = Condition(ext, in_folder, out_folder)
        self.conditions.append(new_condition)
        self.__save()

    def __load(self):
        if os.path.exists('conditions.json'):
            with open('conditions.json', 'r') as f:
                conds = json.load(f)
            for cond in conds:
                new_condition = Condition(cond['ext'], cond['in_folder'], cond['out_folder'])
                self.conditions.append(new_condition)
        else:
            with open('conditions.json', 'w') as f:
                json.dump([], f)

    def __save(self):
        with open('conditions.json', 'w') as f:
            conds = []
            for cond in self.conditions:
                conds.append(cond.to_dict())
            json.dump(conds, f)


class FileObserver(FileSystemEventHandler):
    def __init__(self):
        super().__init__()

    def on_created(self, event):
        print(event)
        return super().on_created(event)
    
    def proccess_file(self):
        pass


class SmartFilter:
    pass


if __name__ == "__main__":
    c = Condition(".png", '~/Downloads/', '~/Downloads/Images')
    c.check_in()
    fo = FileObserver()
    observer = Observer()
    observer.schedule(fo, os.path.expanduser('~/Downloads/'), recursive=True)
    observer.start()
    while True:
        time.sleep(1)
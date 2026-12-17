import tkinter as tk
from tkinter import ttk, messagebox
import psycopg2

# Настройки подключения
DB_CONFIG = {
    "host": "localhost",
    "port": 5432,
    "dbname": "postgres",
    "user": "postgres",
    "password": "your_password"
}

class MusicApp:
    def __init__(self, root):
        self.root = root
        self.root.title("Музыкальный каталог (PostgreSQL)")
        self.root.geometry("850x550")
        self.conn = psycopg2.connect(**DB_CONFIG)
        self.conn.autocommit = True

        # --- Верхняя панель: выбор представления и поиск ---
        top_frame = ttk.Frame(root, padding=10)
        top_frame.pack(fill="x")

        ttk.Label(top_frame, text="Представление:").pack(side="left")
        self.view_var = tk.StringVar(value="v_composition_info")
        views = ["v_composition_info", "v_composition_genres", "v_band_lineup", "v_publishing", "v_rating_details"]
        view_cb = ttk.Combobox(top_frame, textvariable=self.view_var, values=views, state="readonly", width=22)
        view_cb.pack(side="left", padx=5)
        view_cb.bind("<<ComboboxSelected>>", lambda e: self.load_view())

        ttk.Label(top_frame, text="Поиск (find_tracks):").pack(side="left", padx=(15, 5))
        self.search_var = tk.StringVar()
        ttk.Entry(top_frame, textvariable=self.search_var, width=20).pack(side="left")
        ttk.Button(top_frame, text="Найти", command=self.search_tracks).pack(side="left", padx=5)
        ttk.Button(top_frame, text="Сброс", command=self.load_view).pack(side="left")

        # --- Таблица вывода данных ---
        self.tree = ttk.Treeview(root, show="headings")
        self.tree.pack(fill="both", expand=True, padx=10, pady=5)

        # --- Нижняя панель: добавление (CALL) и удаление (DELETE) ---
        bottom_frame = ttk.LabelFrame(root, text="Добавить композицию (CALL add_composition)", padding=10)
        bottom_frame.pack(fill="x", padx=10, pady=10)

        self.title_var = tk.StringVar()
        self.link_var = tk.StringVar()
        self.len_var = tk.StringVar()

        ttk.Label(bottom_frame, text="Название:").grid(row=0, column=0)
        ttk.Entry(bottom_frame, textvariable=self.title_var, width=20).grid(row=0, column=1, padx=5)
        ttk.Label(bottom_frame, text="Ссылка:").grid(row=0, column=2)
        ttk.Entry(bottom_frame, textvariable=self.link_var, width=20).grid(row=0, column=3, padx=5)
        ttk.Label(bottom_frame, text="Длительность:").grid(row=0, column=4)
        ttk.Entry(bottom_frame, textvariable=self.len_var, width=10).grid(row=0, column=5, padx=5)

        ttk.Button(bottom_frame, text="Добавить", command=self.add_composition).grid(row=0, column=6, padx=5)
        ttk.Button(bottom_frame, text="Удалить выбранную строку", command=self.delete_selected).grid(row=0, column=7, padx=15)

        self.load_view()

    def fill_table(self, cursor):
        self.tree.delete(*self.tree.get_children())
        cols = [desc[0] for desc in cursor.description]
        self.tree["columns"] = cols
        for col in cols:
            self.tree.heading(col, text=col)
            self.tree.column(col, width=120)
        for row in cursor.fetchall():
            self.tree.insert("", "end", values=row)

    def load_view(self):
        with self.conn.cursor() as cur:
            cur.execute(f"SELECT * FROM {self.view_var.get()} LIMIT 200;")
            self.fill_table(cur)

    def search_tracks(self):
        with self.conn.cursor() as cur:
            cur.execute("SELECT * FROM find_tracks(%s);", (self.search_var.get(),))
            self.fill_table(cur)

    def add_composition(self):
        try:
            with self.conn.cursor() as cur:
                cur.execute("CALL add_composition(%s, %s, %s);",
                            (self.title_var.get(), self.link_var.get(), self.len_var.get()))
            self.load_view()
        except Exception as e:
            messagebox.showerror("Ошибка БД", str(e))

    def delete_selected(self):
        selected = self.tree.selection()
        if not selected:
            return
        row_values = self.tree.item(selected[0])["values"]
        # Пример удаления композиции по первому столбцу (id_composition)
        try:
            with self.conn.cursor() as cur:
                cur.execute("DELETE FROM composition WHERE id_composition = %s;", (row_values[0],))
            self.load_view()
        except Exception as e:
            messagebox.showerror("Ошибка удаления", str(e))

if __name__ == "__main__":
    root = tk.Tk()
    app = MusicApp(root)
    root.mainloop()

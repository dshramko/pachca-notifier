# Pachca Notifier

Гем для отправки сообщений в корпоративный мессенджер [Пачка](https://pachca.com)
через [входящие webhook'и](https://dev.pachca.com/guides/incoming-webhooks). 
Без runtime-зависимостей — только стандартная библиотека Ruby.

## Установка

Добавьте в Gemfile:

```ruby
gem 'pachca-notifier', git: 'https://github.com/dshramko/pachca-notifier'
```

## Подготовка

1. В Пачке откройте **Автоматизации → Интеграции → Чат-боты и Вебхуки** и создайте бота.
2. На вкладке **Входящий Webhook** скопируйте сгенерированный URL.
3. Добавьте бота в чаты, куда должны приходить уведомления.

> Сообщение публикуется во **все** групповые чаты, где состоит бот.
> Выбрать конкретный чат или отправить личное сообщение через webhook нельзя —
> для этого используйте [API-метод создания сообщения](https://dev.pachca.com/api/messages/create.md).

## Использование

```ruby
require "pachca-notifier"

notifier = Pachca::Notifier.new("https://api.pachca.com/webhooks/XXXXXXXX")
notifier.message("Деплой завершён ✅")
```

Текст поддерживает [markdown-форматирование Пачки](https://dev.pachca.com/guides/markdown):

```ruby
notifier.message("**Внимание!** Сервис [подробности](https://example.com/status)")
```

### Произвольный payload (боты с шаблоном)

Если у бота настроен шаблон (Liquid или Mustache), можно отправлять произвольную
JSON-структуру — Пачка сама сформирует текст сообщения из её полей:

```ruby
notifier.post(client: "Иван Петров", amount: 15_000, status: "оплачен")
```

### Опции HTTP

Любые сеттеры `Net::HTTP` (таймауты и т.п.) можно передать через `http_options`:

```ruby
notifier = Pachca::Notifier.new(url, http_options: { open_timeout: 5, read_timeout: 10 })
```

### Обработка ошибок

Если Пачка ответила не-2xx статусом, выбрасывается `Pachca::Notifier::APIError`:

```ruby
begin
  notifier.message("...")
rescue Pachca::Notifier::APIError => e
  warn "Не удалось отправить уведомление: #{e.message}"
end
```

Пустое сообщение в `message` и невалидный webhook URL вызывают `ArgumentError`.

### Свой HTTP-клиент

Можно подменить транспорт — достаточно объекта с методом `post(uri, payload, options)`:

```ruby
notifier = Pachca::Notifier.new(url, http_client: MyHTTPClient)
```

## Ограничения webhook'а Пачки

- Максимальная длина сообщения — 40 000 символов.
- Пустые сообщения не отправляются.
- Файлы, кнопки и выбор чата через webhook недоступны.

## Разработка

```sh
bundle install
bundle exec rspec
```

## Лицензия

[MIT](LICENSE.txt)

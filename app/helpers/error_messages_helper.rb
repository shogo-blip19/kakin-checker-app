module ErrorMessagesHelper
  # 画面に表示するエラーメッセージの一覧を返す。
  # 「すでに登録されている」ことが分かるエラー（:taken）は、一般的な文言に置き換える
  # （登録されているメールアドレスを、第三者に、知られないようにするため）
  def public_error_messages(record)
    taken_error, other_errors = record.errors.partition { |error| error.type == :taken }

    messages = other_errors.map(&:full_message)
    messages << t("shared.error_messages.try_again") if taken_error.any?
    messages
  end
end

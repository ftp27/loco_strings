# frozen_string_literal: true

# rubocop:disable Layout/LineLength
# rubocop:disable Metrics/BlockLength

RSpec.describe LocoStrings do
  it "has a version number" do
    expect(LocoStrings::VERSION).not_to be nil
  end

  describe ".load" do
    context "when file format is not supported" do
      it "raises an error" do
        expect do
          LocoStrings.load("spec/test_files/test_file.txt")
        end.to raise_error(LocoStrings::Error, "Unsupported file format: .txt")
      end
    end
    context "when file format is supported" do
      it "returns an instance of LocoFile" do
        expect(LocoStrings.load("spec/test_files/Localizable.strings")).to be_a(LocoStrings::LocoFile)
      end
      it "recognize iOS Strings" do
        expect(LocoStrings.load("spec/test_files/Localizable.strings")).to be_a(LocoStrings::IosFile)
      end
      it "recognize Android XML Strings" do
        expect(LocoStrings.load("spec/test_files/strings.xml")).to be_a(LocoStrings::AndroidFile)
      end
      it "returns path to file" do
        expect(LocoStrings.load("spec/test_files/Localizable.strings").file_path).to eq("spec/test_files/Localizable.strings")
      end
      it "updates file path" do
        strings = LocoStrings.load("spec/test_files/Localizable.strings")
        strings.update_file_path("new_path")
        expect(strings.file_path).to eq("new_path")
      end
    end
    context "when strings changed" do
      it "udates value" do
        strings = LocoStrings.load("spec/test_files/Localizable.strings")
        strings.update("test_key_1", "new_value")
        expect(strings.value("test_key_1").value).to eq("new_value")
      end
      it "udates comment" do
        strings = LocoStrings.load("spec/test_files/Localizable.strings")
        strings.update("test_key_1", "new_value", "new_comment")
        expect(strings.value("test_key_1").comment).to eq("new_comment")
      end
      it "deletes key" do
        strings = LocoStrings.load("spec/test_files/Localizable.strings")
        strings.delete("test_key_1")
        expect(strings.value("test_key_1")).to be_nil
      end
    end
  end

  describe "IosFile" do
    it "reads strings from a strings file" do
      strings = LocoStrings.load("spec/test_files/Localizable.strings")
      expect(strings.read).to eq(
        "test_key_1" => LocoStrings::LocoString.new("test_key_1", "test_text_1"),
        "test_key_2" => LocoStrings::LocoString.new("test_key_2", "test_text_2", "test comment for key 2"),
        "test_key_3" => LocoStrings::LocoString.new("test_key_3", "test_text_3")
      )
    end
    it "doesn't fail if file is doent exist" do
      test_path = "spec/test_files/test.strings"
      FileUtils.rm_f(test_path)
      strings = LocoStrings.load(test_path)
      expect(strings.read).to eq({})
    end
    it "makes strings file" do
      test_path = "spec/test_files/test.strings"
      FileUtils.rm_f(test_path)
      strings = LocoStrings.load(test_path)
      strings.update("test_key_1", "test_text_1")
      strings.update("test_key_2", "test_text_2", "test comment for key 2")
      strings.write
      expect(File.exist?(test_path)).to be true
      expect(File.read(test_path)).to eq("\"test_key_1\" = \"test_text_1\";\n/* test comment for key 2 */\n\"test_key_2\" = \"test_text_2\";\n")
      FileUtils.rm_f(test_path)
    end
    it "updates string in a file" do
      test_path = "spec/test_files/test.strings"
      test_strings = "\"test_key_1\" = \"test_text_1\";\n/* test comment for key 2 */\n\"test_key_2\" = \"test_text_2\";\n\"test_key_3\" = \"test_text_3\";\n"
      File.write(test_path, test_strings)
      strings = LocoStrings.load(test_path)
      strings.read
      strings.update("test_key_1", "test_text_1_updated")
      strings.write
      expect(File.read(test_path)).to eq("\"test_key_1\" = \"test_text_1_updated\";\n/* test comment for key 2 */\n\"test_key_2\" = \"test_text_2\";\n\"test_key_3\" = \"test_text_3\";\n")
      FileUtils.rm_f(test_path)
    end
  end

  describe "AndroidFile" do
    it "reads strings from a strings file" do
      expect(LocoStrings.load("spec/test_files/strings.xml").read).to eq(
        "test_key_1" => LocoStrings::LocoString.new("test_key_1", "test_text_1"),
        "test_key_2" => LocoStrings::LocoString.new("test_key_2", "test_text_2", "test comment for key 2"),
        "test_key_3" => LocoStrings::LocoString.new("test_key_3", "test_text_3")
      )
    end
    it "doesn't fail if file is doent exist" do
      test_path = "spec/test_files/test.xml"
      FileUtils.rm_f(test_path)
      strings = LocoStrings.load(test_path)
      expect(strings.read).to eq({})
    end
    it "makes strings file" do
      test_path = "spec/test_files/test.xml"
      FileUtils.rm_f(test_path)
      strings = LocoStrings.load(test_path)
      strings.update("test_key_1", "test_text_1")
      strings.update("test_key_2", "test_text_2", "test comment for key 2")
      strings.write
      expect(File.exist?(test_path)).to be true
      expect(File.read(test_path)).to eq("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<resources>\n  <string name=\"test_key_1\">test_text_1</string>\n  <!--test comment for key 2-->\n  <string name=\"test_key_2\">test_text_2</string>\n</resources>\n")
      FileUtils.rm_f(test_path)
    end
    it "updates string in a file" do
      test_path = "spec/test_files/test.xml"
      test_strings = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<resources>\n  <string name=\"test_key_1\">test_text_1</string>\n  <!--test comment for key 2-->\n  <string name=\"test_key_2\">test_text_2</string>\n  <string name=\"test_key_3\">test_text_3</string>\n</resources>\n"
      File.write(test_path, test_strings)
      strings = LocoStrings.load(test_path)
      strings.read
      strings.update("test_key_1", "test_text_1_updated")
      strings.write
      expect(File.read(test_path)).to eq("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<resources>\n  <string name=\"test_key_1\">test_text_1_updated</string>\n  <!--test comment for key 2-->\n  <string name=\"test_key_2\">test_text_2</string>\n  <string name=\"test_key_3\">test_text_3</string>\n</resources>\n")
      FileUtils.rm_f(test_path)
    end
  end

  describe "XCStringsFile" do
    it "round-trips source keys when the catalog has no localizations" do
      path = "spec/test_files/test.xcstrings"
      entries = {
        "Hello %@" => { "comment" => "Greeting", "extractionState" => "manual", "shouldTranslate" => false },
        "%lld coins" => {}
      }
      File.write(path, JSON.generate("sourceLanguage" => "en", "strings" => entries, "version" => "1.0"))

      strings = LocoStrings.load(path)
      strings.read
      strings.write

      expect(JSON.parse(File.read(path)).fetch("strings")).to eq(entries)
    ensure
      FileUtils.rm_f(path)
    end

    it "keeps a source-only comment alongside translated strings and plural variations" do
      fixture = "spec/test_files/Localizable.xcstrings"
      path = "spec/test_files/test.xcstrings"
      strings = LocoStrings.load(fixture)
      strings.read
      strings.update_file_path(path)
      strings.write

      expect(JSON.parse(File.read(path))).to eq(JSON.parse(File.read(fixture)))
    ensure
      FileUtils.rm_f(path)
    end

    it "reads strings from a strings file" do
      strings = LocoStrings.load("spec/test_files/Localizable.xcstrings")
      result = strings.read
      expect(result).to eq(
        "test_key_1" => LocoStrings::LocoString.new("test_key_1", "test_text_1", nil, "translated"),
        "test_key_2" => LocoStrings::LocoString.new("test_key_2", "test_key_2", "test comment for key 2", "new"),
        "test_key_3" => LocoStrings::LocoString.new("test_key_3", "test_text_3", nil, "new", false),
        "%lld coins" => LocoStrings::LocoVariantions.new(
          "%lld coins",
          {
            "one" => LocoStrings::LocoString.new("one", "%lld coin", nil, "translated"),
            "other" => LocoStrings::LocoString.new("other", "%lld coins", nil, "new")
          }
        )
      )
    end
    it "doesn't fail if file is doent exist" do
      test_path = "spec/test_files/test.xcstrings"
      FileUtils.rm_f(test_path)
      strings = LocoStrings.load(test_path)
      expect(strings.read).to eq({})
    end
    it "makes strings file" do
      test_path = "spec/test_files/test.xcstrings"
      FileUtils.rm_f(test_path)
      strings = LocoStrings.load(test_path)
      strings.select_language("en")
      strings.update("test_key_1", "test_text_1")
      strings.update("test_key_2", "test_key_2", "test comment for key 2")
      strings.update("test_key_3", "test_text_3", nil, nil, "es")
      strings.update_traslatability("test_key_1", false)
      strings.write
      expect(File.exist?(test_path)).to be true
      expected_value = <<~EXPECTED.strip
        {
          "sourceLanguage" : "en",
          "strings" : {
            "test_key_1" : {
              "localizations" : {
                "en" : {
                  "stringUnit" : {
                    "state" : "translated",
                    "value" : "test_text_1"
                  }
                }
              },
              "shouldTranslate" : false
            },
            "test_key_2" : {
              "comment" : "test comment for key 2",
              "localizations" : {
                "en" : {
                  "stringUnit" : {
                    "state" : "translated",
                    "value" : "test_key_2"
                  }
                }
              }
            },
            "test_key_3" : {
              "localizations" : {
                "es" : {
                  "stringUnit" : {
                    "state" : "translated",
                    "value" : "test_text_3"
                  }
                }
              }
            }
          },
          "version" : "1.0"
        }
      EXPECTED
      expect(File.read(test_path)).to eq(expected_value)
      FileUtils.rm_f(test_path)
    end
    it "updates string in a file" do
      test_path = "spec/test_files/test.xcstrings"
      test_strings = <<~XCSTRING.strip
        {
          "sourceLanguage" : "en",
          "strings" : {
            "test_key_1" : {
              "localizations" : {
                "en" : {
                  "stringUnit" : {
                    "state" : "translated",
                    "value" : "test_text_1"
                  }
                },
                "es" : {
                  "stringUnit" : {
                    "state" : "translated",
                    "value" : "test_text_1_es"
                  }
                }
              }
            },
            "test_key_2" : {
              "comment": "test comment for key 2",
              "localizations" : {
                "en" : {
                  "stringUnit" : {
                    "state" : "translated",
                    "value" : "test_text_2"
                  }
                }
              }
            }
          },
          "version" : "1.0"
        }
      XCSTRING
      File.write(test_path, test_strings)
      strings = LocoStrings.load(test_path)
      strings.read
      strings.update("test_key_2", "test_text_2_updated")
      strings.write
      expected_value = <<~EXPECTED.strip
        {
          "sourceLanguage" : "en",
          "strings" : {
            "test_key_1" : {
              "localizations" : {
                "en" : {
                  "stringUnit" : {
                    "state" : "translated",
                    "value" : "test_text_1"
                  }
                },
                "es" : {
                  "stringUnit" : {
                    "state" : "translated",
                    "value" : "test_text_1_es"
                  }
                }
              }
            },
            "test_key_2" : {
              "comment" : "test comment for key 2",
              "localizations" : {
                "en" : {
                  "stringUnit" : {
                    "state" : "translated",
                    "value" : "test_text_2_updated"
                  }
                }
              }
            }
          },
          "version" : "1.0"
        }
      EXPECTED
      expect(File.read(test_path)).to eq(expected_value)
      FileUtils.rm_f(test_path)
    end
    it "updates plural variations" do
      test_path = "spec/test_files/test.xcstrings"
      test_strings = <<~XCSTRING.strip
        {
          "sourceLanguage" : "en",
          "strings" : {
            "%lld coins" : {
              "localizations" : {
                "en" : {
                  "variations" : {
                    "plural" : {
                      "one" : {
                        "stringUnit" : {
                          "state" : "translated",
                          "value" : "%lld coin"
                        }
                      }
                    }
                  }
                }
              }
            }
          },
          "version" : "1.0"
        }
      XCSTRING
      File.write(test_path, test_strings)
      strings = LocoStrings.load(test_path)
      strings.read
      strings.update_variation("%lld coins", "one", "%lld coin_updated", nil, "translated", "es")
      strings.write
      expected_value = <<~EXPECTED.strip
        {
          "sourceLanguage" : "en",
          "strings" : {
            "%lld coins" : {
              "localizations" : {
                "en" : {
                  "variations" : {
                    "plural" : {
                      "one" : {
                        "stringUnit" : {
                          "state" : "translated",
                          "value" : "%lld coin"
                        }
                      }
                    }
                  }
                },
                "es" : {
                  "variations" : {
                    "plural" : {
                      "one" : {
                        "stringUnit" : {
                          "state" : "translated",
                          "value" : "%lld coin_updated"
                        }
                      }
                    }
                  }
                }
              }
            }
          },
          "version" : "1.0"
        }
      EXPECTED
      expect(File.read(test_path)).to eq(expected_value)
      FileUtils.rm_f(test_path)
    end
    it "checks locales order in encoded file" do
      test_path = "spec/test_files/test.xcstrings"
      FileUtils.rm_f(test_path)
      strings = LocoStrings.load(test_path)
      strings.select_language("en")
      strings.update("test_key_1", "test_text_ar", nil, nil, "ar")
      strings.update("test_key_1", "test_text_ru", nil, nil, "ru")
      strings.update("test_key_1", "test_text_de", nil, nil, "de")
      strings.update("test_key_1", "test_text_it", nil, nil, "it")
      strings.update("test_key_1", "test_text_es", nil, nil, "es")
      strings.update("test_key_1", "test_text_fr", nil, nil, "fr")
      strings.update("test_key_1", "test_text_pt-BR", nil, nil, "pt-BR")
      strings.update("test_key_1", "test_text_hi", nil, nil, "hi")
      strings.write
      expect(File.exist?(test_path)).to be true
      expected_value = <<~EXPECTED.strip
        {
          "sourceLanguage" : "en",
          "strings" : {
            "test_key_1" : {
              "localizations" : {
                "ar" : {
                  "stringUnit" : {
                    "state" : "translated",
                    "value" : "test_text_ar"
                  }
                },
                "de" : {
                  "stringUnit" : {
                    "state" : "translated",
                    "value" : "test_text_de"
                  }
                },
                "es" : {
                  "stringUnit" : {
                    "state" : "translated",
                    "value" : "test_text_es"
                  }
                },
                "fr" : {
                  "stringUnit" : {
                    "state" : "translated",
                    "value" : "test_text_fr"
                  }
                },
                "hi" : {
                  "stringUnit" : {
                    "state" : "translated",
                    "value" : "test_text_hi"
                  }
                },
                "it" : {
                  "stringUnit" : {
                    "state" : "translated",
                    "value" : "test_text_it"
                  }
                },
                "pt-BR" : {
                  "stringUnit" : {
                    "state" : "translated",
                    "value" : "test_text_pt-BR"
                  }
                },
                "ru" : {
                  "stringUnit" : {
                    "state" : "translated",
                    "value" : "test_text_ru"
                  }
                }
              }
            }
          },
          "version" : "1.0"
        }
      EXPECTED
      expect(File.read(test_path)).to eq(expected_value)
      FileUtils.rm_f(test_path)
    end
  end
end
# rubocop:enable Layout/LineLength
# rubocop:enable Metrics/BlockLength

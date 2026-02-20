# frozen_string_literal: true

# Base class for item update strategies
class ItemUpdater
  def update(item)
    adjust_quality(item)
    item.sell_in -= 1
    adjust_quality_after_sell_date(item) if item.sell_in.negative?
    item.quality = item.quality.clamp(0, 50)
  end

  private

  def adjust_quality(item)
    item.quality -= 1
  end

  def adjust_quality_after_sell_date(item)
    item.quality -= 1
  end
end

# Updates normal items that degrade in quality over time
class NormalUpdater < ItemUpdater
end

# Updates Aged Brie which increases in quality over time
class AgedBrieUpdater < ItemUpdater
  private

  def adjust_quality(item)
    item.quality += 1
  end

  def adjust_quality_after_sell_date(item)
    item.quality += 1
  end
end

# Sulfuras is a legendary item that never changes
class SulfurasUpdater < ItemUpdater
  def update(_item); end
end

# Updates backstage passes with tiered quality increases
class BackstagePassUpdater < ItemUpdater
  private

  def adjust_quality(item)
    item.quality += quality_increment(item.sell_in)
  end

  def adjust_quality_after_sell_date(item)
    item.quality = 0
  end

  def quality_increment(sell_in)
    return 3 if sell_in <= 5
    return 2 if sell_in <= 10

    1
  end
end

# Manages daily quality updates for all items in the shop
class GildedRose
  UPDATERS = {
    'Aged Brie' => AgedBrieUpdater,
    'Sulfuras, Hand of Ragnaros' => SulfurasUpdater,
    'Backstage passes to a TAFKAL80ETC concert' => BackstagePassUpdater
  }.freeze

  def initialize(items)
    @items = items
  end

  def update_quality
    @items.each { |item| (UPDATERS[item.name] || NormalUpdater).new.update(item) }
  end
end

# Represents an item in the Gilded Rose shop
class Item
  attr_accessor :name, :sell_in, :quality

  def initialize(name, sell_in, quality)
    @name = name
    @sell_in = sell_in
    @quality = quality
  end

  def to_s
    "#{@name}, #{@sell_in}, #{@quality}"
  end
end
